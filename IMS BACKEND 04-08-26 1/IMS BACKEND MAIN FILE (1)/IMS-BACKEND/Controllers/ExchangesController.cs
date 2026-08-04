using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ExchangesController : ControllerBase
    {
        private readonly AppDbContext _context;

        public ExchangesController(AppDbContext context)
        {
            _context = context;
        }




        [HttpGet]
        public async Task<IActionResult> GetExchanges()
        {
            var exchanges = await (
                from exchange in _context.Exchanges.AsNoTracking()
                join salesReturn in _context.SalesReturns.AsNoTracking()
                    on exchange.ReturnId equals salesReturn.ReturnId
                join invoice in _context.Invoices.AsNoTracking()
                    on salesReturn.InvoiceId equals (int?)invoice.InvoiceId into invoiceGroup
                from invoice in invoiceGroup.DefaultIfEmpty()
                join customer in _context.Customers.AsNoTracking()
                    on exchange.CustomerId equals customer.CustomerId into customerGroup
                from customer in customerGroup.DefaultIfEmpty()
                join oldProduct in _context.Products.AsNoTracking()
                    on exchange.OldProductId equals oldProduct.ProductId into oldProductGroup
                from oldProduct in oldProductGroup.DefaultIfEmpty()
                join newProduct in _context.Products.AsNoTracking()
                    on exchange.NewProductId equals newProduct.ProductId into newProductGroup
                from newProduct in newProductGroup.DefaultIfEmpty()
                orderby exchange.ExchangeId descending
                select new
                {
                    exchange.ExchangeId,
                    exchange.ReturnId,
                    ReturnReference = $"RET-{salesReturn.ReturnId:000}",
                    InvoiceId = salesReturn.InvoiceId,
                    InvoiceNumber = invoice != null ? invoice.InvoiceNumber : "",
                    exchange.CustomerId,
                    Customer = customer != null ? customer.Name : "",
                    exchange.OldProductId,
                    OldProduct = oldProduct != null ? oldProduct.Name : "",
                    exchange.OldQty,
                    exchange.OldProductValue,
                    exchange.NewProductId,
                    NewProduct = newProduct != null ? newProduct.Name : "",
                    exchange.NewQty,
                    exchange.NewProductValue,
                    exchange.DifferenceAmount,
                    exchange.SettlementType,
                    exchange.SettlementAmount,
                    exchange.Status,
                    exchange.CreatedAt,
                    exchange.UpdatedAt
                })
                .ToListAsync();

            return Ok(exchanges);
        }




        [HttpGet("{id}")]
        public async Task<IActionResult> GetExchange(int id)
        {
            var exchange = await _context.Exchanges
                .FirstOrDefaultAsync(x => x.ExchangeId == id);

            if (exchange == null)
                return NotFound("Exchange not found.");

            return Ok(exchange);
        }






        [HttpPost]
        public async Task<IActionResult> CreateExchange([FromBody] ExchangeDto dto, CancellationToken cancellationToken)
        {
            var validationError = await ValidateExchangePayload(dto, cancellationToken);
            if (validationError != null)
            {
                return BadRequest(validationError);
            }

            await using var transaction = await _context.Database.BeginTransactionAsync(cancellationToken);



            // Get Sales Return
            var salesReturn = await _context.SalesReturns
                .AsNoTracking()
                .FirstAsync(x => x.ReturnId == dto.ReturnId, cancellationToken);

            // Get old product invoice item
            var invoiceItem = await _context.InvoiceItems
                .AsNoTracking()
                .FirstOrDefaultAsync(x =>
                    x.InvoiceId == salesReturn.InvoiceId &&
                    x.ProductId == dto.OldProductId,
                    cancellationToken);

            if (invoiceItem == null)
            {
                return BadRequest("Original product price not found.");
            }

            // Get replacement product
            var newProduct = await _context.Products
                .AsNoTracking()
                .FirstOrDefaultAsync(x =>
                    x.ProductId == dto.NewProductId,
                    cancellationToken);

            if (newProduct == null)
            {
                return BadRequest("Replacement product not found.");
            }

            decimal oldUnitPrice = invoiceItem.Price;
            decimal newUnitPrice = newProduct.Price ?? 0;

            decimal oldProductValue = dto.OldQty * oldUnitPrice;
            decimal newProductValue = dto.NewQty * newUnitPrice;

            decimal differenceAmount = newProductValue - oldProductValue;

            string settlementType;
            decimal settlementAmount;

            if (differenceAmount > 0)
            {
                settlementType = "Additional Payment";
                settlementAmount = differenceAmount;
            }
            else if (differenceAmount < 0)
            {
                settlementType = "Refund";
                settlementAmount = Math.Abs(differenceAmount);
            }
            else
            {
                settlementType = "Even Exchange";
                settlementAmount = 0;
            }
            var exchange = new Exchange
            {
                ReturnId = dto.ReturnId,
                CustomerId = dto.CustomerId,

                OldProductId = dto.OldProductId,
                OldQty = dto.OldQty,
                OldProductValue = oldProductValue,

                NewProductId = dto.NewProductId,
                NewQty = dto.NewQty,
                NewProductValue = newProductValue,

                DifferenceAmount = differenceAmount,
                SettlementType = settlementType,
                SettlementAmount = settlementAmount,

                Status = string.IsNullOrWhiteSpace(dto.Status) ? "Pending" : dto.Status,
                CreatedAt = DateTime.UtcNow
            };

            _context.Exchanges.Add(exchange);
            await _context.SaveChangesAsync(cancellationToken);

           
            _context.ReturnHistories.Add(new ReturnHistory
            {
                ReturnId = dto.ReturnId,
                OldStatus = salesReturn.Status,
                NewStatus = salesReturn.Status,
                Action = "Exchange Created",
                Actor = User?.Identity?.Name ?? "System",
                Comments = $"Exchange EXC-{exchange.ExchangeId:000} created for invoice-linked return RET-{dto.ReturnId:000}.",
                CreatedAt = DateTime.UtcNow
            });

            if (settlementAmount > 0 && salesReturn.InvoiceId.HasValue)
            {
                _context.CustomerReturnAdjustments.Add(new CustomerReturnAdjustment
                {
                    ReturnId = salesReturn.ReturnId,
                    CustomerId = salesReturn.CustomerId,
                    InvoiceId = salesReturn.InvoiceId,
                    AdjustmentType = settlementType == "Refund" ? "Exchange Refund Due" : "Exchange Collection Due",
                    Amount = settlementAmount,
                    Status = "Pending",
                    Notes = $"Settlement for exchange EXC-{exchange.ExchangeId:000}.",
                    CreatedAt = DateTime.UtcNow
                });
            }

            await _context.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);

            return Ok(exchange);
        }





        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateExchange(int id, ExchangeDto dto)
        {
            var exchange = await _context.Exchanges
                .FirstOrDefaultAsync(x => x.ExchangeId == id);

            if (exchange == null)
                return NotFound("Exchange not found.");

            // Validate request
            var validationError = await ValidateExchangePayload(
     dto,
     CancellationToken.None,
     id);

            if (validationError != null)
            {
                return BadRequest(validationError);
            }

            // Get Sales Return
            var salesReturn = await _context.SalesReturns
                .AsNoTracking()
                .FirstAsync(x => x.ReturnId == dto.ReturnId);

            // Get original invoice item
            var invoiceItem = await _context.InvoiceItems
                .AsNoTracking()
                .FirstOrDefaultAsync(x =>
                    x.InvoiceId == salesReturn.InvoiceId &&
                    x.ProductId == dto.OldProductId);

            if (invoiceItem == null)
            {
                return BadRequest("Original product price not found.");
            }

            // Get replacement product
            var newProduct = await _context.Products
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.ProductId == dto.NewProductId);

            if (newProduct == null)
            {
                return BadRequest("Replacement product not found.");
            }

            decimal oldUnitPrice = invoiceItem.Price;
            decimal newUnitPrice = newProduct.Price ?? 0;

            decimal oldProductValue = dto.OldQty * oldUnitPrice;
            decimal newProductValue = dto.NewQty * newUnitPrice;

            decimal differenceAmount = newProductValue - oldProductValue;

            string settlementType;
            decimal settlementAmount;

            if (differenceAmount > 0)
            {
                settlementType = "Additional Payment";
                settlementAmount = differenceAmount;
            }
            else if (differenceAmount < 0)
            {
                settlementType = "Refund";
                settlementAmount = Math.Abs(differenceAmount);
            }
            else
            {
                settlementType = "Even Exchange";
                settlementAmount = 0;
            }

            exchange.ReturnId = dto.ReturnId;
            exchange.CustomerId = dto.CustomerId;

            exchange.OldProductId = dto.OldProductId;
            exchange.OldQty = dto.OldQty;
            exchange.OldProductValue = oldProductValue;

            exchange.NewProductId = dto.NewProductId;
            exchange.NewQty = dto.NewQty;
            exchange.NewProductValue = newProductValue;

            exchange.DifferenceAmount = differenceAmount;
            exchange.SettlementType = settlementType;
            exchange.SettlementAmount = settlementAmount;

            exchange.Status = string.IsNullOrWhiteSpace(dto.Status)
                ? exchange.Status
                : dto.Status;

            exchange.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return Ok(exchange);
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteExchange(int id)
        {
            var exchange = await _context.Exchanges
                .FirstOrDefaultAsync(x => x.ExchangeId == id);

            if (exchange == null)
                return NotFound("Exchange not found.");

            _context.Exchanges.Remove(exchange);

            await _context.SaveChangesAsync();

            return Ok("Exchange deleted successfully.");
        }




        [HttpPut("{id}/status")]
        public async Task<IActionResult> UpdateStatus(int id, string status)
        {
            var exchange = await _context.Exchanges.FindAsync(id);

            if (exchange == null)
                return NotFound();

            exchange.Status = status;
            exchange.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return Ok(exchange);
        }




        [HttpPost("{id}/move-next")]
        public async Task<IActionResult> MoveNext(int id)
        {
            var exchange = await _context.Exchanges.FindAsync(id);

            if (exchange == null)
                return NotFound();

            exchange.Status = exchange.Status switch
            {
                "Pending" => "Approved",
                "Approved" => "Product Received",
                "Product Received" => "Inspection",
                "Inspection" => "Exchange Allocated",
                "Exchange Allocated" => "Payment Adjustment",
                "Payment Adjustment" => "Completed",
                _ => exchange.Status
            };

            exchange.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return Ok(exchange);
        }

        private async Task<string?> ValidateExchangePayload(
     ExchangeDto dto,
     CancellationToken cancellationToken,
     int? exchangeId = null)
        {
            if (dto == null)
            {
                return "Exchange payload is required.";
            }

            if (dto.ReturnId <= 0)
            {
                return "A processed return reference is required.";
            }

            if (dto.CustomerId <= 0)
            {
                return "Customer is required.";
            }

            if (dto.OldProductId <= 0 || dto.NewProductId <= 0)
            {
                return "Both returned product and replacement product are required.";
            }
            if (dto.OldProductId == dto.NewProductId)
            {
                return "Replacement product cannot be the same as the returned product.";
            }

            if (dto.OldQty <= 0 || dto.NewQty <= 0)
            {
                return "Exchange quantities must be greater than zero.";
            }

            var salesReturn = await _context.SalesReturns
                .AsNoTracking()
                .FirstOrDefaultAsync(item => item.ReturnId == dto.ReturnId, cancellationToken);

            if (salesReturn == null)
            {
                return "Return record was not found.";
            }

            if (!salesReturn.InvoiceId.HasValue)
            {
                return "Exchange requires a return that references an invoice.";
            }

            if (salesReturn.Status != "Processed")
            {
                return "Exchange can be created only after the invoice-linked return is processed.";
            }

            if (salesReturn.CustomerId != dto.CustomerId)
            {
                return "Exchange customer must match the invoice return customer.";
            }

            var invoiceLineExists = await _context.InvoiceItems
                .AsNoTracking()
                .AnyAsync(item =>
                    item.InvoiceId == salesReturn.InvoiceId.Value &&
                    item.ProductId == dto.OldProductId,
                    cancellationToken);

            if (!invoiceLineExists)
            {
                return "Returned product does not exist on the selected invoice.";
            }

            var returnedQuantity = await _context.SalesReturnItems
                .AsNoTracking()
                .Where(item =>
                    item.ReturnId == dto.ReturnId &&
                    item.ProductId == dto.OldProductId)
                .SumAsync(item => item.Quantity ?? 0, cancellationToken);

            if (returnedQuantity <= 0)
            {
                return "Returned product does not exist on the selected return.";
            }

            var exchangedQuantity = await _context.Exchanges
    .AsNoTracking()
    .Where(item =>
        item.ReturnId == dto.ReturnId &&
        item.OldProductId == dto.OldProductId &&
        (!exchangeId.HasValue || item.ExchangeId != exchangeId.Value))
    .SumAsync(item => item.OldQty, cancellationToken);

            if (exchangedQuantity + dto.OldQty > returnedQuantity)
            {
                return $"Exchange quantity exceeds returned quantity. Returned: {returnedQuantity}, already exchanged: {exchangedQuantity}, requested: {dto.OldQty}.";
            }

            var replacementExists = await _context.Products
                .AsNoTracking()
                .AnyAsync(item => item.ProductId == dto.NewProductId, cancellationToken);

            if (!replacementExists)
            {
                return "Replacement product was not found.";
            }

            return null;
        }





    }
}
