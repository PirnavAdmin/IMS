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
    public class PurchaseReturnInspectionsController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly ILogger<PurchaseReturnInspectionsController> _logger;

        public PurchaseReturnInspectionsController(
            AppDbContext context,
            AuditLogService auditLogService,
            ILogger<PurchaseReturnInspectionsController> logger)
        {
            _context = context;
            _auditLogService = auditLogService;
            _logger = logger;
        }

        // ─────────────────────────────────────────────
        // GET /api/purchasereturnInspections
        // ─────────────────────────────────────────────
        [HttpGet]
        public async Task<IActionResult> GetInspections(CancellationToken cancellationToken = default)
        {
            var query =
                from ins in _context.PurchaseReturnInspections.AsNoTracking()
                join ret in _context.PurchaseReturns.AsNoTracking()
                    on ins.ReturnId equals ret.ReturnId into retGroup
                from purchaseReturn in retGroup.DefaultIfEmpty()
                join sup in _context.Suppliers.AsNoTracking()
                    on ins.SupplierId equals sup.SupplierId into supGroup
                from supplier in supGroup.DefaultIfEmpty()
                join prod in _context.Products.AsNoTracking()
                    on ins.ProductId equals prod.ProductId into prodGroup
                from product in prodGroup.DefaultIfEmpty()
                select new PurchaseReturnInspectionListDto
                {
                    InspectionId = ins.InspectionId,
                    InspectionNumber = ins.InspectionNumber,
                    ReturnId = ins.ReturnId,
                    ReturnNumber = purchaseReturn != null ? purchaseReturn.ReturnNumber : null,
                    SupplierId = ins.SupplierId,
                    SupplierName = supplier != null ? supplier.Name : null,
                    ProductId = ins.ProductId,
                    ProductName = product != null ? product.Name : null,
                    Quantity = ins.Quantity,
                    InspectorName = ins.InspectorName,
                    InspectionDate = ins.InspectionDate,
                    Condition = ins.Condition,
                    Result = ins.Result,
                    RecommendedAction = ins.RecommendedAction,
                    Status = ins.Status
                };

            var result = await query.OrderByDescending(i => i.InspectionDate).ToListAsync(cancellationToken);
            return Ok(ApiResponse<object>.Ok(result, $"{result.Count} record(s) found."));
        }

        // ─────────────────────────────────────────────
        // GET /api/purchasereturnInspections/{id}
        // ─────────────────────────────────────────────
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetInspection(int id, CancellationToken cancellationToken = default)
        {
            var ins = await _context.PurchaseReturnInspections
                .AsNoTracking()
                .FirstOrDefaultAsync(i => i.InspectionId == id, cancellationToken);

            if (ins == null)
                return NotFound(ApiResponse<object>.Fail("Inspection not found.", traceId: HttpContext.TraceIdentifier));

            var ret = await _context.PurchaseReturns.AsNoTracking()
                .FirstOrDefaultAsync(r => r.ReturnId == ins.ReturnId, cancellationToken);
            var supplier = ins.SupplierId.HasValue
                ? await _context.Suppliers.AsNoTracking().FirstOrDefaultAsync(s => s.SupplierId == ins.SupplierId, cancellationToken)
                : null;
            var product = ins.ProductId.HasValue
                ? await _context.Products.AsNoTracking().FirstOrDefaultAsync(p => p.ProductId == ins.ProductId, cancellationToken)
                : null;

            var detail = new PurchaseReturnInspectionDetailDto
            {
                InspectionId = ins.InspectionId,
                InspectionNumber = ins.InspectionNumber,
                ReturnId = ins.ReturnId,
                ReturnNumber = ret?.ReturnNumber,
                SupplierId = ins.SupplierId,
                SupplierName = supplier?.Name,
                ProductId = ins.ProductId,
                ProductName = product?.Name,
                Quantity = ins.Quantity,
                InspectorName = ins.InspectorName,
                InspectionDate = ins.InspectionDate,
                Condition = ins.Condition,
                Result = ins.Result,
                RecommendedAction = ins.RecommendedAction,
                Notes = ins.Notes,
                Status = ins.Status,
                CreatedBy = ins.CreatedBy,
                CreatedAt = ins.CreatedAt,
                UpdatedAt = ins.UpdatedAt
            };

            return Ok(ApiResponse<object>.Ok(detail));
        }

        // ─────────────────────────────────────────────
        // POST /api/purchasereturnInspections
        // ─────────────────────────────────────────────
        [HttpPost]
        public async Task<IActionResult> CreateInspection(
            [FromBody] CreatePurchaseReturnInspectionDto dto,
            CancellationToken cancellationToken = default)
        {
            // Validate return
            var ret = await _context.PurchaseReturns.FirstOrDefaultAsync(r => r.ReturnId == dto.ReturnId && !r.IsDeleted, cancellationToken);
            if (ret == null)
                return BadRequest(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));

            // Validate product
            var returnItem = await _context.PurchaseReturnItems
    .FirstOrDefaultAsync(x => x.ReturnId == dto.ReturnId, cancellationToken);

            if (returnItem == null)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Purchase return item not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            var lastCount = await _context.PurchaseReturnInspections.CountAsync(cancellationToken);
            var inspectionNumber = $"PIN-{(lastCount + 1):D5}";

            var inspection = new PurchaseReturnInspection
            {
                InspectionNumber = inspectionNumber,
                ReturnId = dto.ReturnId,
                ProductId = returnItem.ProductId,
                SupplierId = ret.SupplierId,
                Quantity = (int)returnItem.ReturnQty,
                InspectorName = dto.InspectorName,
                InspectionDate = dto.InspectionDate,
                Condition = dto.Condition,
                Result = dto.Result,
                RecommendedAction = dto.RecommendedAction,
                Notes = dto.Notes,
                Status = "Pending",
                CreatedBy = userName,
                CreatedAt = DateTime.UtcNow
            };

            _context.PurchaseReturnInspections.Add(inspection);
            await _context.SaveChangesAsync(cancellationToken);

            await _auditLogService.LogAsync("CREATE", "PurchaseReturnInspection", inspection.InspectionId,
                $"Inspection {inspectionNumber} created for return {ret.ReturnNumber}.", "purchase_return_inspections", cancellationToken);

            return CreatedAtAction(nameof(GetInspection),
                new { id = inspection.InspectionId },
                ApiResponse<object>.Ok(new { inspection.InspectionId, inspection.InspectionNumber }, "Inspection created successfully."));
        }

        // ─────────────────────────────────────────────
        // PUT /api/purchasereturnInspections/{id}
        // ─────────────────────────────────────────────
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateInspection(
            int id,
            [FromBody] UpdatePurchaseReturnInspectionDto dto,
            CancellationToken cancellationToken = default)
        {
            var ins = await _context.PurchaseReturnInspections
                .FirstOrDefaultAsync(i => i.InspectionId == id, cancellationToken);

            if (ins == null)
                return NotFound(ApiResponse<object>.Fail("Inspection not found.", traceId: HttpContext.TraceIdentifier));

            if (!string.IsNullOrWhiteSpace(dto.InspectorName)) ins.InspectorName = dto.InspectorName;
            if (dto.InspectionDate.HasValue) ins.InspectionDate = dto.InspectionDate.Value;
            if (!string.IsNullOrWhiteSpace(dto.Condition)) ins.Condition = dto.Condition;
            if (dto.Result != null) ins.Result = dto.Result;
            if (dto.RecommendedAction != null) ins.RecommendedAction = dto.RecommendedAction;
            if (dto.Notes != null) ins.Notes = dto.Notes;
            if (!string.IsNullOrWhiteSpace(dto.Status)) ins.Status = dto.Status;

            ins.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            await _auditLogService.LogAsync("UPDATE", "PurchaseReturnInspection", id,
                $"Inspection {ins.InspectionNumber} updated.", "purchase_return_inspections", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { ins.InspectionId, ins.Status }, "Inspection updated."));
        }

        // ─────────────────────────────────────────────
        // PATCH /api/purchasereturnInspections/{id}/complete
        // ─────────────────────────────────────────────
        [HttpPatch("{id:int}/complete")]
        public async Task<IActionResult> CompleteInspection(int id, CancellationToken cancellationToken = default)
        {
            var ins = await _context.PurchaseReturnInspections
                .FirstOrDefaultAsync(i => i.InspectionId == id, cancellationToken);

            if (ins == null)
                return NotFound(ApiResponse<object>.Fail("Inspection not found.", traceId: HttpContext.TraceIdentifier));

            ins.Status = "Completed";
            ins.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            await _auditLogService.LogAsync("STATUS_CHANGE", "PurchaseReturnInspection", id,
                $"Inspection {ins.InspectionNumber} marked as Completed.", "purchase_return_inspections", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { ins.InspectionId, ins.Status }, "Inspection marked as Completed."));
        }


        // GET: api/PurchaseReturnInspections/purchase-returns
        [HttpGet("purchase-returns")]
        public async Task<IActionResult> GetPurchaseReturnsForInspection(
            CancellationToken cancellationToken = default)
        {
            var returns = await (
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
                    productId = p.ProductId,
                    productName = p.Name,
                    quantity = pri.ReturnQty
                })
                .ToListAsync(cancellationToken);

            return Ok(ApiResponse<object>.Ok(
                returns,
                $"{returns.Count} purchase return(s) found."));
        }


    }
}
