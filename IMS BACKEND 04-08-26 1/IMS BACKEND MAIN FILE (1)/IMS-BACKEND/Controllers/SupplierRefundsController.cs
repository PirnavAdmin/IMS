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
    public class SupplierRefundsController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly ILogger<SupplierRefundsController> _logger;

        public SupplierRefundsController(AppDbContext context, AuditLogService auditLogService,
            ILogger<SupplierRefundsController> logger)
        { _context = context; _auditLogService = auditLogService; _logger = logger; }

        [HttpGet]
        public async Task<IActionResult> GetSupplierRefunds(CancellationToken cancellationToken = default)
        {
            var query =
                from sr in _context.SupplierRefunds.AsNoTracking()
                join ret in _context.PurchaseReturns.AsNoTracking() on sr.ReturnId equals ret.ReturnId into rg
                from purchaseReturn in rg.DefaultIfEmpty()
                join sup in _context.Suppliers.AsNoTracking() on sr.SupplierId equals sup.SupplierId into sg
                from supplier in sg.DefaultIfEmpty()
                join dn in _context.PurchaseDebitNotes.AsNoTracking() on sr.DebitNoteId equals dn.DebitNoteId into dg
                from debitNote in dg.DefaultIfEmpty()
                select new SupplierRefundListDto
                {
                    RefundId = sr.RefundId,
                    RefundNumber = sr.RefundNumber,
                    ReturnId = sr.ReturnId,
                    ReturnNumber = purchaseReturn != null ? purchaseReturn.ReturnNumber : null,
                    SupplierId = sr.SupplierId,
                    SupplierName = supplier != null ? supplier.Name : null,
                    DebitNoteId = sr.DebitNoteId,
                    DebitNoteNumber = debitNote != null ? debitNote.DebitNoteNumber : null,
                    RefundDate = sr.RefundDate,
                    Amount = sr.Amount,
                    RefundMethod = sr.RefundMethod,
                    ReferenceNumber = sr.ReferenceNumber,
                    Status = sr.Status
                };

            var result = await query.OrderByDescending(r => r.RefundDate).ToListAsync(cancellationToken);
            return Ok(ApiResponse<object>.Ok(result, $"{result.Count} record(s) found."));
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetSupplierRefund(int id, CancellationToken cancellationToken = default)
        {
            var sr = await _context.SupplierRefunds.AsNoTracking()
                .FirstOrDefaultAsync(r => r.RefundId == id, cancellationToken);
            if (sr == null) return NotFound(ApiResponse<object>.Fail("Supplier refund not found.", traceId: HttpContext.TraceIdentifier));

            var ret = await _context.PurchaseReturns.AsNoTracking().FirstOrDefaultAsync(r => r.ReturnId == sr.ReturnId, cancellationToken);
            var supplier = sr.SupplierId.HasValue ? await _context.Suppliers.AsNoTracking().FirstOrDefaultAsync(s => s.SupplierId == sr.SupplierId, cancellationToken) : null;
            var debitNote = sr.DebitNoteId.HasValue ? await _context.PurchaseDebitNotes.AsNoTracking().FirstOrDefaultAsync(d => d.DebitNoteId == sr.DebitNoteId, cancellationToken) : null;

            return Ok(ApiResponse<object>.Ok(new SupplierRefundDetailDto
            {
                RefundId = sr.RefundId,
                RefundNumber = sr.RefundNumber,
                ReturnId = sr.ReturnId,
                ReturnNumber = ret?.ReturnNumber,
                SupplierId = sr.SupplierId,
                SupplierName = supplier?.Name,
                DebitNoteId = sr.DebitNoteId,
                DebitNoteNumber = debitNote?.DebitNoteNumber,
                RefundDate = sr.RefundDate,
                Amount = sr.Amount,
                RefundMethod = sr.RefundMethod,
                ReferenceNumber = sr.ReferenceNumber,
                Notes = sr.Notes,
                Status = sr.Status,
                CreatedBy = sr.CreatedBy,
                CreatedAt = sr.CreatedAt,
                UpdatedAt = sr.UpdatedAt
            }));
        }

        [HttpPost]
        public async Task<IActionResult> CreateSupplierRefund(
            [FromBody] CreateSupplierRefundDto dto, CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns.FirstOrDefaultAsync(r => r.ReturnId == dto.ReturnId && !r.IsDeleted, cancellationToken);
            if (ret == null) return BadRequest(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));
            var supplier = await _context.Suppliers.FirstOrDefaultAsync(s => s.SupplierId == dto.SupplierId, cancellationToken);
            if (supplier == null) return BadRequest(ApiResponse<object>.Fail("Supplier not found.", traceId: HttpContext.TraceIdentifier));

            if (dto.DebitNoteId.HasValue)
            {
                var dn = await _context.PurchaseDebitNotes.FirstOrDefaultAsync(d => d.DebitNoteId == dto.DebitNoteId, cancellationToken);
                if (dn == null) return BadRequest(ApiResponse<object>.Fail("Debit note not found.", traceId: HttpContext.TraceIdentifier));
            }

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            var lastCount = await _context.SupplierRefunds.CountAsync(cancellationToken);
            var refundNumber = $"SRF-{(lastCount + 1):D5}";

            var refund = new SupplierRefund
            {
                RefundNumber = refundNumber,
                ReturnId = dto.ReturnId,
                SupplierId = dto.SupplierId,
                DebitNoteId = dto.DebitNoteId,
                RefundDate = dto.RefundDate,
                Amount = dto.Amount,
                RefundMethod = dto.RefundMethod,
                ReferenceNumber = dto.ReferenceNumber,
                Notes = dto.Notes,
                Status = "Pending",
                CreatedBy = userName,
                CreatedAt = DateTime.UtcNow
            };

            _context.SupplierRefunds.Add(refund);
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("CREATE", "SupplierRefund", refund.RefundId,
                $"Supplier refund {refundNumber} created for return {ret.ReturnNumber}.", "supplier_refunds", cancellationToken);

            return CreatedAtAction(nameof(GetSupplierRefund), new { id = refund.RefundId },
                ApiResponse<object>.Ok(new { refund.RefundId, refund.RefundNumber, refund.Status }, "Supplier refund created."));
        }

        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateSupplierRefund(
            int id, [FromBody] UpdateSupplierRefundDto dto, CancellationToken cancellationToken = default)
        {
            var sr = await _context.SupplierRefunds.FirstOrDefaultAsync(r => r.RefundId == id, cancellationToken);
            if (sr == null) return NotFound(ApiResponse<object>.Fail("Supplier refund not found.", traceId: HttpContext.TraceIdentifier));
            if (sr.Status == "Received") return BadRequest(ApiResponse<object>.Fail("Received refunds cannot be modified.", traceId: HttpContext.TraceIdentifier));

            if (dto.RefundDate.HasValue) sr.RefundDate = dto.RefundDate.Value;
            if (dto.Amount.HasValue) sr.Amount = dto.Amount.Value;
            if (dto.RefundMethod != null) sr.RefundMethod = dto.RefundMethod;
            if (dto.ReferenceNumber != null) sr.ReferenceNumber = dto.ReferenceNumber;
            if (dto.Notes != null) sr.Notes = dto.Notes;
            if (!string.IsNullOrWhiteSpace(dto.Status)) sr.Status = dto.Status;
            sr.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("UPDATE", "SupplierRefund", id,
                $"Supplier refund {sr.RefundNumber} updated.", "supplier_refunds", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { sr.RefundId, sr.Status }, "Supplier refund updated."));
        }

        [HttpPatch("{id:int}/receive")]
        public async Task<IActionResult> MarkReceived(int id, CancellationToken cancellationToken = default)
        {
            var sr = await _context.SupplierRefunds.FirstOrDefaultAsync(r => r.RefundId == id, cancellationToken);
            if (sr == null) return NotFound(ApiResponse<object>.Fail("Supplier refund not found.", traceId: HttpContext.TraceIdentifier));

            sr.Status = "Received"; sr.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("STATUS_CHANGE", "SupplierRefund", id,
                $"Supplier refund {sr.RefundNumber} marked as Received.", "supplier_refunds", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { sr.RefundId, sr.Status }, "Supplier refund marked as Received."));
        }


        [HttpGet("purchase-returns")]
        public async Task<IActionResult> GetPurchaseReturns(
    CancellationToken cancellationToken = default)
        {
            var data = await _context.PurchaseReturns
                .AsNoTracking()
                .Where(r => !r.IsDeleted)
                .OrderByDescending(r => r.ReturnId)
                .Select(r => new
                {
                    returnId = r.ReturnId,
                    returnNumber = r.ReturnNumber
                })
                .ToListAsync(cancellationToken);

            return Ok(ApiResponse<object>.Ok(data));
        }


        [HttpGet("debit-notes")]
        public async Task<IActionResult> GetDebitNotes(
    CancellationToken cancellationToken = default)
        {
            var data = await _context.PurchaseDebitNotes
                .AsNoTracking()
                .OrderByDescending(d => d.DebitNoteId)
                .Select(d => new
                {
                    debitNoteId = d.DebitNoteId,
                    debitNoteNumber = d.DebitNoteNumber,
                    amount = d.Amount
                })
                .ToListAsync(cancellationToken);

            return Ok(ApiResponse<object>.Ok(data));
        }


    }
}
