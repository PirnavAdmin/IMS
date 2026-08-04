using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class DamagesController : ControllerBase
    {
        private readonly AppDbContext _context;

        public DamagesController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> GetDamages()
        {
            var damages = await (
                from damage in _context.Damages.AsNoTracking()
                join product in _context.Products.AsNoTracking()
                    on damage.ProductId equals product.ProductId into productGroup
                from product in productGroup.DefaultIfEmpty()
                orderby damage.DamageId descending
                select new
                {
                    damage.DamageId,
                    damage.ReturnId,
                    ReturnReference = $"RET-{damage.ReturnId:000}",
                    damage.InspectionId,
                    damage.ProductId,
                    Product = product != null ? product.Name : "",
                    Sku = !string.IsNullOrWhiteSpace(damage.Sku) ? damage.Sku : product != null ? product.SKU : "",
                    damage.DamageType,
                    damage.Severity,
                    damage.ActionTaken,
                    damage.AssessedBy,
                    damage.Remarks,
                    damage.Status,
                    damage.CreatedAt,
                    damage.UpdatedAt
                })
                .ToListAsync();

            return Ok(damages);
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetDamage(int id)
        {
            var damage = await _context.Damages
                .FirstOrDefaultAsync(x => x.DamageId == id);

            if (damage == null)
                return NotFound("Damage record not found.");

            return Ok(damage);
        }

        [HttpPost]
        public async Task<IActionResult> CreateDamage(DamageDto dto)
        {
            // Check whether the sales return exists
            var salesReturn = await _context.SalesReturns
                .FirstOrDefaultAsync(x => x.ReturnId == dto.ReturnId);

            if (salesReturn == null)
                return BadRequest("Sales return not found.");

            // Check whether the sales return is linked to an invoice
            if (salesReturn.InvoiceId == null)
                return BadRequest("Invoice not found for this sales return.");

            // Find the returned product in the invoice
            var invoiceItem = await _context.InvoiceItems
                .FirstOrDefaultAsync(x =>
                    x.InvoiceId == salesReturn.InvoiceId &&
                    x.ProductId == dto.ProductId);

            if (invoiceItem == null)
                return BadRequest("Returned product not found in the invoice.");

            // Validate damage quantity
            if (dto.DamageQuantity > invoiceItem.Quantity)
                return BadRequest("Damage quantity cannot exceed the returned quantity.");


            var damage = new Damage
            {
                ReturnId = dto.ReturnId,
                InspectionId = dto.InspectionId,
                ProductId = dto.ProductId,
                DamageQuantity = dto.DamageQuantity,
                Sku = dto.Sku,
                DamageType = dto.DamageType,
                Severity = dto.Severity,
                ActionTaken = dto.ActionTaken,
                AssessedBy = dto.AssessedBy,
                Remarks = dto.Remarks,
                Status = "Pending",
                CreatedAt = DateTime.UtcNow
            };

            try
            {
                _context.Damages.Add(damage);
                await _context.SaveChangesAsync();

                return Ok(damage);
            }
            catch (Exception ex)
            {
                return BadRequest(ex.InnerException?.Message ?? ex.Message);
            }
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateDamage(int id, DamageDto dto)
        {
            var damage = await _context.Damages
                .FirstOrDefaultAsync(x => x.DamageId == id);

            if (damage == null)
                return NotFound("Damage record not found.");

            // Check whether the sales return exists
            var salesReturn = await _context.SalesReturns
                .FirstOrDefaultAsync(x => x.ReturnId == dto.ReturnId);

            if (salesReturn == null)
                return BadRequest("Sales return not found.");

            // Check whether the sales return is linked to an invoice
            if (salesReturn.InvoiceId == null)
                return BadRequest("Invoice not found for this sales return.");

            // Find the returned product in the invoice
            var invoiceItem = await _context.InvoiceItems
                .FirstOrDefaultAsync(x =>
                    x.InvoiceId == salesReturn.InvoiceId &&
                    x.ProductId == dto.ProductId);

            if (invoiceItem == null)
                return BadRequest("Returned product not found in the invoice.");

            // Validate damage quantity
            if (dto.DamageQuantity > invoiceItem.Quantity)
                return BadRequest("Damage quantity cannot exceed the returned quantity.");

            damage.ReturnId = dto.ReturnId;
            damage.InspectionId = dto.InspectionId;
            damage.ProductId = dto.ProductId;
            damage.DamageQuantity = dto.DamageQuantity;
            damage.Sku = dto.Sku;
            damage.DamageType = dto.DamageType;
            damage.Severity = dto.Severity;
            damage.ActionTaken = dto.ActionTaken;
            damage.AssessedBy = dto.AssessedBy;
            damage.Remarks = dto.Remarks;
            damage.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return Ok(damage);
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteDamage(int id)
        {
            var damage = await _context.Damages
                .FirstOrDefaultAsync(x => x.DamageId == id);

            if (damage == null)
                return NotFound("Damage record not found.");

            _context.Damages.Remove(damage);
            await _context.SaveChangesAsync();

            return Ok("Damage deleted successfully.");
        }
    }
}
