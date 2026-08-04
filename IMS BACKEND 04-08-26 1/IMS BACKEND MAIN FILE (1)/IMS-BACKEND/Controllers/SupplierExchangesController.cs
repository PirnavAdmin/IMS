using System.Security.Claims;
using IMSBackend.Contracts;
using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.Models;
using IMSBackend.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class SupplierExchangesController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly ILogger<SupplierExchangesController> _logger;

        public SupplierExchangesController(
            AppDbContext context,
            AuditLogService auditLogService,
            ILogger<SupplierExchangesController> logger)
        {
            _context = context;
            _auditLogService = auditLogService;
            _logger = logger;
        }

        [HttpGet]
        public async Task<IActionResult> GetSupplierExchanges(CancellationToken cancellationToken = default)
        {
            var query =
                from ex in _context.SupplierExchanges.AsNoTracking()
                join ret in _context.PurchaseReturns.AsNoTracking() on ex.ReturnId equals ret.ReturnId into rg
                from purchaseReturn in rg.DefaultIfEmpty()
                join sup in _context.Suppliers.AsNoTracking() on ex.SupplierId equals sup.SupplierId into sg
                from supplier in sg.DefaultIfEmpty()
                join op in _context.Products.AsNoTracking() on ex.OriginalProductId equals op.ProductId into og
                from originalProduct in og.DefaultIfEmpty()
                join rp in _context.Products.AsNoTracking() on ex.ReplacementProductId equals rp.ProductId into rpg
                from replacementProduct in rpg.DefaultIfEmpty()
                select new SupplierExchangeListDto
                {
                    ExchangeId = ex.ExchangeId,
                    ExchangeNumber = ex.ExchangeNumber,
                    ReturnId = ex.ReturnId,
                    ReturnNumber = purchaseReturn != null ? purchaseReturn.ReturnNumber : null,
                    SupplierId = ex.SupplierId,
                    SupplierName = supplier != null ? supplier.Name : null,
                    OriginalProductId = ex.OriginalProductId,
                    OriginalProductName = originalProduct != null ? originalProduct.Name : null,
                    ReplacementProductId = ex.ReplacementProductId,
                    ReplacementProductName = replacementProduct != null ? replacementProduct.Name : null,
                    Quantity = ex.Quantity,
                    ExpectedDate = ex.ExpectedDate,
                    ReceivedDate = ex.ReceivedDate,
                    Status = ex.Status
                };

            var result = await query.OrderByDescending(e => e.ExchangeId).ToListAsync(cancellationToken);
            return Ok(ApiResponse<object>.Ok(result, $"{result.Count} record(s) found."));
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetSupplierExchange(int id, CancellationToken cancellationToken = default)
        {
            var ex = await _context.SupplierExchanges.AsNoTracking()
                .FirstOrDefaultAsync(e => e.ExchangeId == id, cancellationToken);
            if (ex == null) return NotFound(ApiResponse<object>.Fail("Supplier exchange not found.", traceId: HttpContext.TraceIdentifier));

            var ret = await _context.PurchaseReturns.AsNoTracking().FirstOrDefaultAsync(r => r.ReturnId == ex.ReturnId, cancellationToken);
            var supplier = ex.SupplierId.HasValue ? await _context.Suppliers.AsNoTracking().FirstOrDefaultAsync(s => s.SupplierId == ex.SupplierId, cancellationToken) : null;
            var originalProduct = ex.OriginalProductId.HasValue ? await _context.Products.AsNoTracking().FirstOrDefaultAsync(p => p.ProductId == ex.OriginalProductId, cancellationToken) : null;
            var replacementProduct = ex.ReplacementProductId.HasValue ? await _context.Products.AsNoTracking().FirstOrDefaultAsync(p => p.ProductId == ex.ReplacementProductId, cancellationToken) : null;

            return Ok(ApiResponse<object>.Ok(new SupplierExchangeDetailDto
            {
                ExchangeId = ex.ExchangeId,
                ExchangeNumber = ex.ExchangeNumber,
                ReturnId = ex.ReturnId,
                ReturnNumber = ret?.ReturnNumber,
                SupplierId = ex.SupplierId,
                SupplierName = supplier?.Name,
                OriginalProductId = ex.OriginalProductId,
                OriginalProductName = originalProduct?.Name,
                ReplacementProductId = ex.ReplacementProductId,
                ReplacementProductName = replacementProduct?.Name,
                Quantity = ex.Quantity,
                ExpectedDate = ex.ExpectedDate,
                ReceivedDate = ex.ReceivedDate,
                Status = ex.Status,
                Notes = ex.Notes,
                CreatedBy = ex.CreatedBy,
                CreatedAt = ex.CreatedAt,
                UpdatedAt = ex.UpdatedAt
            }));
        }

        [HttpPost]
        public async Task<IActionResult> CreateSupplierExchange(
            [FromBody] CreateSupplierExchangeDto dto, CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns.FirstOrDefaultAsync(r => r.ReturnId == dto.ReturnId && !r.IsDeleted, cancellationToken);
            if (ret == null) return BadRequest(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));
            if (ret.ReturnType != "Exchange") return BadRequest(ApiResponse<object>.Fail("Only 'Exchange' type returns can create supplier exchanges.", traceId: HttpContext.TraceIdentifier));
            var supplier = await _context.Suppliers.FirstOrDefaultAsync(s => s.SupplierId == dto.SupplierId, cancellationToken);
            if (supplier == null) return BadRequest(ApiResponse<object>.Fail("Supplier not found.", traceId: HttpContext.TraceIdentifier));

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            var lastCount = await _context.SupplierExchanges.CountAsync(cancellationToken);
            var exchangeNumber = $"PEX-{(lastCount + 1):D5}";

            var exchange = new SupplierExchange
            {
                ExchangeNumber = exchangeNumber,
                ReturnId = dto.ReturnId,
                SupplierId = dto.SupplierId,
                OriginalProductId = dto.OriginalProductId,
                ReplacementProductId = dto.ReplacementProductId,
                Quantity = dto.Quantity,
                ExpectedDate = dto.ExpectedDate,
                Status = "Requested",
                Notes = dto.Notes,
                CreatedBy = userName,
                CreatedAt = DateTime.UtcNow
            };

            _context.SupplierExchanges.Add(exchange);
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("CREATE", "SupplierExchange", exchange.ExchangeId,
                $"Supplier exchange {exchangeNumber} created.", "supplier_exchanges", cancellationToken);

            return CreatedAtAction(nameof(GetSupplierExchange), new { id = exchange.ExchangeId },
                ApiResponse<object>.Ok(new { exchange.ExchangeId, exchange.ExchangeNumber, exchange.Status }, "Supplier exchange created."));
        }

        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateSupplierExchange(
            int id, [FromBody] UpdateSupplierExchangeDto dto, CancellationToken cancellationToken = default)
        {
            var ex = await _context.SupplierExchanges.FirstOrDefaultAsync(e => e.ExchangeId == id, cancellationToken);
            if (ex == null) return NotFound(ApiResponse<object>.Fail("Supplier exchange not found.", traceId: HttpContext.TraceIdentifier));

            if (dto.ReplacementProductId.HasValue) ex.ReplacementProductId = dto.ReplacementProductId;
            if (dto.Quantity.HasValue) ex.Quantity = dto.Quantity.Value;
            if (dto.ExpectedDate.HasValue) ex.ExpectedDate = dto.ExpectedDate;
            if (dto.ReceivedDate.HasValue) ex.ReceivedDate = dto.ReceivedDate;
            if (!string.IsNullOrWhiteSpace(dto.Status)) ex.Status = dto.Status;
            if (dto.Notes != null) ex.Notes = dto.Notes;
            ex.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync(cancellationToken);
            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            await _auditLogService.LogAsync("UPDATE", "SupplierExchange", id,
                $"Supplier exchange {ex.ExchangeNumber} updated.", "supplier_exchanges", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { ex.ExchangeId, ex.Status }, "Supplier exchange updated."));
        }

        [HttpPatch("{id:int}/status")]
        public async Task<IActionResult> UpdateStatus(
            int id, [FromBody] UpdatePurchaseReturnStatusDto dto, CancellationToken cancellationToken = default)
        {
            var ex = await _context.SupplierExchanges.FirstOrDefaultAsync(e => e.ExchangeId == id, cancellationToken);
            if (ex == null) return NotFound(ApiResponse<object>.Fail("Supplier exchange not found.", traceId: HttpContext.TraceIdentifier));

            ex.Status = dto.Status;
            ex.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);
            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            await _auditLogService.LogAsync("STATUS_CHANGE", "SupplierExchange", id,
                $"Supplier exchange {ex.ExchangeNumber} status changed to '{dto.Status}'.", "supplier_exchanges", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { ex.ExchangeId, ex.Status }, $"Status updated to '{dto.Status}'."));
        }


        // GET: api/SupplierExchanges/purchase-returns
        [HttpGet("purchase-returns")]
        public async Task<IActionResult> GetPurchaseReturnsForExchange(
            CancellationToken cancellationToken = default)
        {
            var purchaseReturns = await (
                from pr in _context.PurchaseReturns.AsNoTracking()
                join s in _context.Suppliers.AsNoTracking()
                    on pr.SupplierId equals s.SupplierId
                join pri in _context.PurchaseReturnItems.AsNoTracking()
                    on pr.ReturnId equals pri.ReturnId
                join p in _context.Products.AsNoTracking()
                    on pri.ProductId equals p.ProductId
                where !pr.IsDeleted
                select new
                {
                    returnId = pr.ReturnId,
                    returnNumber = pr.ReturnNumber,

                    supplierId = s.SupplierId,
                    supplierName = s.Name,

                    originalProductId = p.ProductId,
                    originalProductName = p.Name,

                    quantity = pri.ReturnQty
                })
                .ToListAsync(cancellationToken);

            return Ok(purchaseReturns);
        }

    }
}
