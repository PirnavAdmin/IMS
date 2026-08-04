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
    public class PurchaseReturnsController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly ILogger<PurchaseReturnsController> _logger;

        public PurchaseReturnsController(
            AppDbContext context,
            AuditLogService auditLogService,
            ILogger<PurchaseReturnsController> logger)
        {
            _context = context;
            _auditLogService = auditLogService;
            _logger = logger;
        }

        // ─────────────────────────────────────────────
        // GET /api/purchasereturns
        // ─────────────────────────────────────────────
        [HttpGet]
        public async Task<IActionResult> GetPurchaseReturns(CancellationToken cancellationToken = default)
        {
            var query =
                from r in _context.PurchaseReturns.AsNoTracking()
                join s in _context.Suppliers.AsNoTracking()
                    on r.SupplierId equals s.SupplierId into supplierGroup
                from supplier in supplierGroup.DefaultIfEmpty()
                join g in _context.GoodsReceipts.AsNoTracking()
                    on r.GrnId equals g.GrnId into grnGroup
                from grn in grnGroup.DefaultIfEmpty()
                join po in _context.PurchaseOrders.AsNoTracking()
                    on r.PoId equals po.PoId into poGroup
                from purchaseOrder in poGroup.DefaultIfEmpty()
                where !r.IsDeleted
                select new PurchaseReturnListDto
                {
                    ReturnId = r.ReturnId,
                    ReturnNumber = r.ReturnNumber,
                    GrnId = r.GrnId,
                    GrnNumber = grn != null ? grn.GrnNumber : null,
                    PoId = r.PoId,
                    PoNumber = purchaseOrder != null ? purchaseOrder.PoNumber : null,
                    SupplierId = r.SupplierId,
                    SupplierName = supplier != null ? supplier.Name : null,
                    ReturnDate = r.ReturnDate,
                    ReturnType = r.ReturnType,
                    ItemCount = _context.PurchaseReturnItems.Count(i => i.ReturnId == r.ReturnId),
                    TotalReturnAmount = r.TotalReturnAmount,
                    Status = r.Status,
                    CreatedBy = r.CreatedBy
                };

            var result = await query.OrderByDescending(r => r.ReturnDate).ToListAsync(cancellationToken);
            return Ok(ApiResponse<object>.Ok(result, $"{result.Count} record(s) found."));
        }

        // ─────────────────────────────────────────────
        // GET /api/purchasereturns/{id}
        // ─────────────────────────────────────────────
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetPurchaseReturn(int id, CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns
                .AsNoTracking()
                .FirstOrDefaultAsync(r => r.ReturnId == id && !r.IsDeleted, cancellationToken);

            if (ret == null)
                return NotFound(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));

            var supplier = ret.SupplierId.HasValue
                ? await _context.Suppliers.AsNoTracking().FirstOrDefaultAsync(s => s.SupplierId == ret.SupplierId, cancellationToken)
                : null;

            var grn = ret.GrnId.HasValue
                ? await _context.GoodsReceipts.AsNoTracking().FirstOrDefaultAsync(g => g.GrnId == ret.GrnId, cancellationToken)
                : null;

            var po = ret.PoId.HasValue
                ? await _context.PurchaseOrders.AsNoTracking().FirstOrDefaultAsync(p => p.PoId == ret.PoId, cancellationToken)
                : null;

            var warehouse = ret.WarehouseId.HasValue
                ? await _context.Warehouses.AsNoTracking().FirstOrDefaultAsync(w => w.WarehouseId == ret.WarehouseId, cancellationToken)
                : null;

            var items = await (
                from i in _context.PurchaseReturnItems.AsNoTracking()
                join p in _context.Products.AsNoTracking() on i.ProductId equals p.ProductId into pg
                from product in pg.DefaultIfEmpty()
                join u in _context.Units.AsNoTracking() on i.UnitId equals u.UnitId into ug
                from unit in ug.DefaultIfEmpty()
                where i.ReturnId == id
                select new PurchaseReturnItemDto
                {
                    ItemId = i.ItemId,
                    ProductId = i.ProductId,
                    ProductName = product != null ? product.Name : null,
                    VariantId = i.VariantId,
                    UnitId = i.UnitId,
                    UnitName = unit != null ? unit.Name : null,
                    ReceivedQty = i.ReceivedQty,
                    ReturnedQty = i.ReturnedQty,
                    AvailableQty = i.AvailableQty,
                    ReturnQty = i.ReturnQty,
                    UnitCost = i.UnitCost,
                    TaxPercent = i.TaxPercent,
                    Amount = i.Amount,
                    Reason = i.Reason,
                    Condition = i.Condition
                }).ToListAsync(cancellationToken);

            var attachments = await _context.PurchaseReturnAttachments
                .AsNoTracking()
                .Where(a => a.ReturnId == id)
                .Select(a => new PurchaseReturnAttachmentDto
                {
                    AttachmentId = a.AttachmentId,
                    FileName = a.FileName,
                    FilePath = a.FilePath,
                    FileType = a.FileType,
                    FileSize = a.FileSize,
                    UploadedBy = a.UploadedBy,
                    UploadedAt = a.UploadedAt
                }).ToListAsync(cancellationToken);

            var detail = new PurchaseReturnDetailDto
            {
                ReturnId = ret.ReturnId,
                ReturnNumber = ret.ReturnNumber,
                GrnId = ret.GrnId,
                GrnNumber = grn?.GrnId.ToString(),
                PoId = ret.PoId,
                PoNumber = po?.PoNumber,
                SupplierId = ret.SupplierId,
                SupplierName = supplier?.Name,
                WarehouseId = ret.WarehouseId,
                WarehouseName = warehouse?.Name,
                ReturnDate = ret.ReturnDate,
                ReturnType = ret.ReturnType,
                ReturnReason = ret.ReturnReason,
                ReferenceNumber = ret.ReferenceNumber,
                Remarks = ret.Remarks,
                Subtotal = ret.Subtotal,
                TaxReversal = ret.TaxReversal,
                TotalReturnAmount = ret.TotalReturnAmount,
                Status = ret.Status,
                CreatedBy = ret.CreatedBy,
                CreatedAt = ret.CreatedAt,
                Items = items,
                Attachments = attachments
            };

            return Ok(ApiResponse<object>.Ok(detail));
        }

        // ─────────────────────────────────────────────
        // POST /api/purchasereturns
        // ─────────────────────────────────────────────
        [HttpPost]
        public async Task<IActionResult> CreatePurchaseReturn(
            [FromBody] CreatePurchaseReturnDto dto,
            CancellationToken cancellationToken = default)
        {
            if (dto == null)
                return BadRequest(ApiResponse<object>.Fail("Payload is required.", traceId: HttpContext.TraceIdentifier));

            // Validate supplier
            var supplier = await _context.Suppliers.FirstOrDefaultAsync(s => s.SupplierId == dto.SupplierId, cancellationToken);
            if (supplier == null)
                return BadRequest(ApiResponse<object>.Fail("Supplier not found.", traceId: HttpContext.TraceIdentifier));

            // Validate GRN
            var grn = await _context.GoodsReceipts.FirstOrDefaultAsync(g => g.GrnId == dto.GrnId, cancellationToken);
            if (grn == null)
                return BadRequest(ApiResponse<object>.Fail("Goods receipt not found.", traceId: HttpContext.TraceIdentifier));

            // Validate warehouse
            var warehouse = await _context.Warehouses.FirstOrDefaultAsync(w => w.WarehouseId == dto.WarehouseId, cancellationToken);
            if (warehouse == null)
                return BadRequest(ApiResponse<object>.Fail("Warehouse not found.", traceId: HttpContext.TraceIdentifier));

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";

            // Generate return number
            var lastCount = await _context.PurchaseReturns.CountAsync(cancellationToken);
            var returnNumber = $"PR-{(lastCount + 1):D5}";

            decimal subtotal = 0;
            decimal taxReversal = 0;
            var itemEntities = new List<PurchaseReturnItem>();

            foreach (var itemDto in dto.Items)
            {
                var product = await _context.Products.FirstOrDefaultAsync(p => p.ProductId == itemDto.ProductId, cancellationToken);
                if (product == null)
                    return BadRequest(ApiResponse<object>.Fail($"Product ID {itemDto.ProductId} not found.", traceId: HttpContext.TraceIdentifier));

                var amount = itemDto.ReturnQty * itemDto.UnitCost;
                var tax = amount * (itemDto.TaxPercent / 100);
                subtotal += amount;
                taxReversal += tax;

                itemEntities.Add(new PurchaseReturnItem
                {
                    ProductId = itemDto.ProductId,
                    VariantId = itemDto.VariantId,
                    UnitId = itemDto.UnitId,
                    ReturnQty = itemDto.ReturnQty,
                    UnitCost = itemDto.UnitCost,
                    TaxPercent = itemDto.TaxPercent,
                    Amount = amount + tax,
                    Reason = itemDto.Reason,
                    Condition = itemDto.Condition,
                    CreatedAt = DateTime.UtcNow
                });
            }

            var purchaseReturn = new PurchaseReturn
            {
                ReturnNumber = returnNumber,
                GrnId = dto.GrnId,
                PoId = dto.PoId,
                SupplierId = dto.SupplierId,
                WarehouseId = dto.WarehouseId,
                ReturnDate = dto.ReturnDate,
                ReturnType = dto.ReturnType,
                ReturnReason = dto.ReturnReason,
                ReferenceNumber = dto.ReferenceNumber,
                Remarks = dto.Remarks,
                Subtotal = subtotal,
                TaxReversal = taxReversal,
                TotalReturnAmount = subtotal + taxReversal,
                Status = "Draft",
                CreatedBy = userName,
                CreatedAt = DateTime.UtcNow,
                Items = itemEntities
            };

            _context.PurchaseReturns.Add(purchaseReturn);
            await _context.SaveChangesAsync(cancellationToken);

            await _auditLogService.LogAsync(
                "CREATE",
                "PurchaseReturn",
                purchaseReturn.ReturnId,
                $"Purchase return {returnNumber} created.",
                "purchase_returns",
                cancellationToken);

            return CreatedAtAction(nameof(GetPurchaseReturn),
                new { id = purchaseReturn.ReturnId },
                ApiResponse<object>.Ok(new { purchaseReturn.ReturnId, purchaseReturn.ReturnNumber, purchaseReturn.Status },
                    "Purchase return created successfully."));
        }

        // ─────────────────────────────────────────────
        // PUT /api/purchasereturns/{id}
        // ─────────────────────────────────────────────
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdatePurchaseReturn(
            int id,
            [FromBody] UpdatePurchaseReturnDto dto,
            CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns
                .Include(r => r.Items)
                .FirstOrDefaultAsync(r => r.ReturnId == id && !r.IsDeleted, cancellationToken);

            if (ret == null)
                return NotFound(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));

            if (ret.Status != "Draft")
                return BadRequest(ApiResponse<object>.Fail("Only Draft returns can be updated.", traceId: HttpContext.TraceIdentifier));

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";

            if (dto.ReturnDate.HasValue) ret.ReturnDate = dto.ReturnDate.Value;
            if (!string.IsNullOrWhiteSpace(dto.ReturnType)) ret.ReturnType = dto.ReturnType;
            if (!string.IsNullOrWhiteSpace(dto.ReturnReason)) ret.ReturnReason = dto.ReturnReason;
            if (dto.ReferenceNumber != null) ret.ReferenceNumber = dto.ReferenceNumber;
            if (dto.Remarks != null) ret.Remarks = dto.Remarks;

            if (dto.Items != null && dto.Items.Any())
            {
                _context.PurchaseReturnItems.RemoveRange(ret.Items);
                decimal subtotal = 0;
                decimal taxReversal = 0;

                foreach (var itemDto in dto.Items)
                {
                    var amount = itemDto.ReturnQty * itemDto.UnitCost;
                    var tax = amount * (itemDto.TaxPercent / 100);
                    subtotal += amount;
                    taxReversal += tax;

                    ret.Items.Add(new PurchaseReturnItem
                    {
                        ProductId = itemDto.ProductId,
                        VariantId = itemDto.VariantId,
                        UnitId = itemDto.UnitId,
                        ReturnQty = itemDto.ReturnQty,
                        UnitCost = itemDto.UnitCost,
                        TaxPercent = itemDto.TaxPercent,
                        Amount = amount + tax,
                        Reason = itemDto.Reason,
                        Condition = itemDto.Condition,
                        CreatedAt = DateTime.UtcNow
                    });
                }

                ret.Subtotal = subtotal;
                ret.TaxReversal = taxReversal;
                ret.TotalReturnAmount = subtotal + taxReversal;
            }

            ret.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);

            await _auditLogService.LogAsync("UPDATE", "PurchaseReturn", id,
                $"Purchase return {ret.ReturnNumber} updated.", "purchase_returns", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { ret.ReturnId, ret.Status }, "Purchase return updated."));
        }

        // ─────────────────────────────────────────────
        // PATCH /api/purchasereturns/{id}/status
        // ─────────────────────────────────────────────
        [HttpPatch("{id:int}/status")]
        public async Task<IActionResult> UpdateStatus(
            int id,
            [FromBody] UpdatePurchaseReturnStatusDto dto,
            CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns
                .FirstOrDefaultAsync(r => r.ReturnId == id && !r.IsDeleted, cancellationToken);

            if (ret == null)
                return NotFound(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            var now = DateTime.UtcNow;

            var allowedTransitions = new Dictionary<string, List<string>>
            {
                ["Draft"] = new() { "Pending Approval" },
                ["Pending Approval"] = new() { "Approved", "Rejected" },
                ["Approved"] = new() { "Dispatched" },
                ["Dispatched"] = new() { "Completed" }
            };

            if (!allowedTransitions.TryGetValue(ret.Status, out var allowed) || !allowed.Contains(dto.Status))
                return BadRequest(ApiResponse<object>.Fail(
                    $"Cannot transition from '{ret.Status}' to '{dto.Status}'.",
                    traceId: HttpContext.TraceIdentifier));

            ret.Status = dto.Status;

            switch (dto.Status)
            {
                case "Approved":
                    ret.ApprovedBy = userName;
                    ret.ApprovedAt = now;
                    break;
                case "Rejected":
                    ret.RejectedBy = userName;
                    ret.RejectedAt = now;
                    break;
                case "Dispatched":
                    ret.DispatchedBy = userName;
                    ret.DispatchedAt = now;
                    break;
            }

            ret.UpdatedAt = now;
            await _context.SaveChangesAsync(cancellationToken);

            await _auditLogService.LogAsync("STATUS_CHANGE", "PurchaseReturn", id,
                $"Return {ret.ReturnNumber} moved to '{dto.Status}'.", "purchase_returns", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { ret.ReturnId, ret.Status }, $"Status updated to '{dto.Status}'."));
        }

        // ─────────────────────────────────────────────
        // POST /api/purchasereturns/{id}/submit
        // ─────────────────────────────────────────────
        [HttpPost("{id:int}/submit")]
        public async Task<IActionResult> SubmitForApproval(int id, CancellationToken cancellationToken = default)
        {
            var dto = new UpdatePurchaseReturnStatusDto { Status = "Pending Approval" };
            return await UpdateStatus(id, dto, cancellationToken);
        }

        // ─────────────────────────────────────────────
        // DELETE /api/purchasereturns/{id}
        // ─────────────────────────────────────────────
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeletePurchaseReturn(int id, CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns
                .FirstOrDefaultAsync(r => r.ReturnId == id && !r.IsDeleted, cancellationToken);

            if (ret == null)
                return NotFound(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));

            if (ret.Status != "Draft")
                return BadRequest(ApiResponse<object>.Fail("Only Draft returns can be deleted.", traceId: HttpContext.TraceIdentifier));

            ret.IsDeleted = true;
            ret.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            await _auditLogService.LogAsync("DELETE", "PurchaseReturn", id,
                $"Purchase return {ret.ReturnNumber} deleted.", "purchase_returns", cancellationToken);

            return Ok(ApiResponse<object>.Ok(null, "Purchase return deleted."));
        }
    }
}
