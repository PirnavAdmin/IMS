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
    public class PurchaseDebitNotesController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly ILogger<PurchaseDebitNotesController> _logger;

        public PurchaseDebitNotesController(AppDbContext context, AuditLogService auditLogService,
            ILogger<PurchaseDebitNotesController> logger)
        { _context = context; _auditLogService = auditLogService; _logger = logger; }

        [HttpGet]
        public async Task<IActionResult> GetDebitNotes(CancellationToken cancellationToken = default)
        {
            var query =
                from dn in _context.PurchaseDebitNotes.AsNoTracking()
                join ret in _context.PurchaseReturns.AsNoTracking() on dn.ReturnId equals ret.ReturnId into rg
                from purchaseReturn in rg.DefaultIfEmpty()
                join sup in _context.Suppliers.AsNoTracking() on dn.SupplierId equals sup.SupplierId into sg
                from supplier in sg.DefaultIfEmpty()
                let applied = _context.SupplierRefunds
                    .Where(r => r.DebitNoteId == dn.DebitNoteId && (r.Status == "Received" || r.Status == "Fully Received"))
                    .Sum(r => r.Amount)
                select new PurchaseDebitNoteListDto
                {
                    DebitNoteId = dn.DebitNoteId,
                    DebitNoteNumber = dn.DebitNoteNumber,
                    ReturnId = dn.ReturnId,
                    ReturnNumber = purchaseReturn != null ? purchaseReturn.ReturnNumber : null,
                    SupplierId = dn.SupplierId,
                    SupplierName = supplier != null ? supplier.Name : null,
                    IssueDate = dn.IssueDate,
                    Amount = dn.Amount,
                    TaxAmount = dn.TaxAmount,
                    TotalAmount = dn.TotalAmount,
                    Status = dn.Status,
                    Applied = applied,
                    Balance = dn.TotalAmount - applied
                };

            var result = await query.OrderByDescending(d => d.IssueDate).ToListAsync(cancellationToken);
            return Ok(ApiResponse<object>.Ok(result, $"{result.Count} record(s) found."));
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetDebitNote(int id, CancellationToken cancellationToken = default)
        {
            var dn = await _context.PurchaseDebitNotes.AsNoTracking()
                .FirstOrDefaultAsync(d => d.DebitNoteId == id, cancellationToken);
            if (dn == null) return NotFound(ApiResponse<object>.Fail("Debit note not found.", traceId: HttpContext.TraceIdentifier));

            var ret = await _context.PurchaseReturns.AsNoTracking().FirstOrDefaultAsync(r => r.ReturnId == dn.ReturnId, cancellationToken);
            var supplier = dn.SupplierId.HasValue ? await _context.Suppliers.AsNoTracking().FirstOrDefaultAsync(s => s.SupplierId == dn.SupplierId, cancellationToken) : null;
            var applied = await _context.SupplierRefunds
                .Where(r => r.DebitNoteId == dn.DebitNoteId && (r.Status == "Received" || r.Status == "Fully Received"))
                .SumAsync(r => r.Amount, cancellationToken);

            return Ok(ApiResponse<object>.Ok(new PurchaseDebitNoteDetailDto
            {
                DebitNoteId = dn.DebitNoteId,
                DebitNoteNumber = dn.DebitNoteNumber,
                ReturnId = dn.ReturnId,
                ReturnNumber = ret?.ReturnNumber,
                SupplierId = dn.SupplierId,
                SupplierName = supplier?.Name,
                IssueDate = dn.IssueDate,
                Amount = dn.Amount,
                TaxAmount = dn.TaxAmount,
                TotalAmount = dn.TotalAmount,
                Reason = dn.Reason,
                Notes = dn.Notes,
                Status = dn.Status,
                Applied = applied,
                Balance = dn.TotalAmount - applied,
                CreatedBy = dn.CreatedBy,
                CreatedAt = dn.CreatedAt,
                UpdatedAt = dn.UpdatedAt
            }));
        }

        [HttpPost]
        public async Task<IActionResult> CreateDebitNote(
            [FromBody] CreatePurchaseDebitNoteDto dto, CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns.FirstOrDefaultAsync(r => r.ReturnId == dto.ReturnId && !r.IsDeleted, cancellationToken);
            if (ret == null) return BadRequest(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));
            var supplier = await _context.Suppliers.FirstOrDefaultAsync(s => s.SupplierId == dto.SupplierId, cancellationToken);
            if (supplier == null) return BadRequest(ApiResponse<object>.Fail("Supplier not found.", traceId: HttpContext.TraceIdentifier));

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            var lastCount = await _context.PurchaseDebitNotes.CountAsync(cancellationToken);
            var debitNoteNumber = $"DN-{(lastCount + 1):D5}";

            var debitNote = new PurchaseDebitNote
            {
                DebitNoteNumber = debitNoteNumber,
                ReturnId = dto.ReturnId,
                SupplierId = dto.SupplierId,
                IssueDate = dto.IssueDate,
                Amount = dto.Amount,
                TaxAmount = dto.TaxAmount,
                TotalAmount = dto.Amount + dto.TaxAmount,
                Reason = dto.Reason,
                Notes = dto.Notes,
                Status = "Draft",
                CreatedBy = userName,
                CreatedAt = DateTime.UtcNow
            };

            _context.PurchaseDebitNotes.Add(debitNote);
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("CREATE", "PurchaseDebitNote", debitNote.DebitNoteId,
                $"Debit note {debitNoteNumber} created for return {ret.ReturnNumber}.", "purchase_debit_notes", cancellationToken);

            return CreatedAtAction(nameof(GetDebitNote), new { id = debitNote.DebitNoteId },
                ApiResponse<object>.Ok(new { debitNote.DebitNoteId, debitNote.DebitNoteNumber, debitNote.Status }, "Debit note created."));
        }

        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateDebitNote(
            int id, [FromBody] UpdatePurchaseDebitNoteDto dto, CancellationToken cancellationToken = default)
        {
            var dn = await _context.PurchaseDebitNotes.FirstOrDefaultAsync(d => d.DebitNoteId == id, cancellationToken);
            if (dn == null) return NotFound(ApiResponse<object>.Fail("Debit note not found.", traceId: HttpContext.TraceIdentifier));
            if (dn.Status != "Draft") return BadRequest(ApiResponse<object>.Fail("Only Draft debit notes can be updated.", traceId: HttpContext.TraceIdentifier));

            if (dto.IssueDate.HasValue) dn.IssueDate = dto.IssueDate.Value;
            if (dto.Amount.HasValue) dn.Amount = dto.Amount.Value;
            if (dto.TaxAmount.HasValue) dn.TaxAmount = dto.TaxAmount.Value;
            dn.TotalAmount = dn.Amount + dn.TaxAmount;
            if (dto.Reason != null) dn.Reason = dto.Reason;
            if (dto.Notes != null) dn.Notes = dto.Notes;
            if (!string.IsNullOrWhiteSpace(dto.Status)) dn.Status = dto.Status;
            dn.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("UPDATE", "PurchaseDebitNote", id,
                $"Debit note {dn.DebitNoteNumber} updated.", "purchase_debit_notes", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { dn.DebitNoteId, dn.Status }, "Debit note updated."));
        }

        [HttpPatch("{id:int}/send")]
        public async Task<IActionResult> SendDebitNote(int id, CancellationToken cancellationToken = default)
        {
            var dn = await _context.PurchaseDebitNotes.FirstOrDefaultAsync(d => d.DebitNoteId == id, cancellationToken);
            if (dn == null) return NotFound(ApiResponse<object>.Fail("Debit note not found.", traceId: HttpContext.TraceIdentifier));
            if (dn.Status != "Draft") return BadRequest(ApiResponse<object>.Fail("Only Draft debit notes can be sent.", traceId: HttpContext.TraceIdentifier));

            dn.Status = "Sent"; dn.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("STATUS_CHANGE", "PurchaseDebitNote", id,
                $"Debit note {dn.DebitNoteNumber} sent to supplier.", "purchase_debit_notes", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { dn.DebitNoteId, dn.Status }, "Debit note sent."));
        }
    }
}
