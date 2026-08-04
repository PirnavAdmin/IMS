using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.DTOs.CreditNotes;
using IMSBackend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CreditNotesController : ControllerBase
    {
        private readonly AppDbContext _context;

        public CreditNotesController(AppDbContext context)
        {
            _context = context;
        }

        // ======================================================
        // GET ALL CREDIT NOTES
        // ======================================================
        [HttpGet]
        public async Task<IActionResult> GetCreditNotes()
        {
            var creditNotes = await _context.CreditNotes
                .OrderByDescending(x => x.CreditNoteId)
                .ToListAsync();

            return Ok(creditNotes);
        }

        // ======================================================
        // GET CREDIT NOTE BY ID
        // ======================================================
        [HttpGet("{id}")]
        public async Task<IActionResult> GetCreditNote(int id)
        {
            var creditNote = await _context.CreditNotes
                .FirstOrDefaultAsync(x => x.CreditNoteId == id);

            if (creditNote == null)
                return NotFound("Credit Note not found.");

            return Ok(creditNote);
        }

        // ======================================================
        // CREATE CREDIT NOTE
        // ======================================================
        [HttpPost]
        public async Task<IActionResult> CreateCreditNote([FromBody] CreditNoteDto dto)
        {
            try
            {
                // Validate Sales Return
                var salesReturn = await _context.SalesReturns
                    .FirstOrDefaultAsync(x => x.ReturnId == dto.ReturnId);

                if (salesReturn == null)
                    return BadRequest("Sales return not found.");

                // Validate Customer
                if (salesReturn.CustomerId != dto.CustomerId)
                    return BadRequest("Customer does not belong to the selected sales return.");

                // Prevent duplicate Credit Notes
                var creditNoteExists = await _context.CreditNotes
                    .AnyAsync(x => x.ReturnId == dto.ReturnId);

                if (creditNoteExists)
                    return BadRequest("A Credit Note already exists for this Sales Return.");

                var creditNote = new CreditNote
                {
                    ReturnId = dto.ReturnId,
                    CustomerId = dto.CustomerId,
                    CreditNoteNumber = dto.CreditNoteNumber,
                    Amount = dto.Amount,
                    UsedAmount = 0,
                    RemainingAmount = dto.Amount,
                    Status = "Active",
                    CreatedAt = DateTime.UtcNow
                };

                _context.CreditNotes.Add(creditNote);
                await _context.SaveChangesAsync();

                return Ok(new
                {
                    Message = "Credit Note created successfully.",
                    CreditNote = creditNote
                });
            }
            catch (Exception ex)
            {
                return BadRequest(ex.InnerException?.Message ?? ex.Message);
            }
        }
        // ======================================================
        // UPDATE CREDIT NOTE
        // ======================================================
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateCreditNote(int id, [FromBody] CreditNoteDto dto)
        {
            var creditNote = await _context.CreditNotes
                .FirstOrDefaultAsync(x => x.CreditNoteId == id);

            if (creditNote == null)
                return NotFound("Credit Note not found.");

            // Validate Sales Return
            var salesReturn = await _context.SalesReturns
                .FirstOrDefaultAsync(x => x.ReturnId == dto.ReturnId);

            if (salesReturn == null)
                return BadRequest("Sales return not found.");

            // Validate Customer
            if (salesReturn.CustomerId != dto.CustomerId)
                return BadRequest("Customer does not belong to the selected sales return.");

            // Prevent duplicate Credit Notes
            var duplicate = await _context.CreditNotes
                .AnyAsync(x => x.ReturnId == dto.ReturnId &&
                               x.CreditNoteId != id);

            if (duplicate)
                return BadRequest("A Credit Note already exists for this Sales Return.");

            creditNote.ReturnId = dto.ReturnId;
            creditNote.CustomerId = dto.CustomerId;
            creditNote.CreditNoteNumber = dto.CreditNoteNumber;
            creditNote.Amount = dto.Amount;

            // Update remaining amount only if not used
            if (creditNote.UsedAmount == 0)
            {
                creditNote.RemainingAmount = dto.Amount;
            }

            creditNote.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return Ok(new
            {
                Message = "Credit Note updated successfully.",
                CreditNote = creditNote
            });
        }

        // ======================================================
        // DELETE CREDIT NOTE
        // ======================================================
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteCreditNote(int id)
        {
            var creditNote = await _context.CreditNotes
                .FirstOrDefaultAsync(x => x.CreditNoteId == id);

            if (creditNote == null)
                return NotFound("Credit Note not found.");

            // Do not allow deletion if already consumed
            if (creditNote.UsedAmount > 0)
            {
                return BadRequest("Cannot delete a credit note that has already been used.");
            }

            _context.CreditNotes.Remove(creditNote);
            await _context.SaveChangesAsync();

            return Ok("Credit Note deleted successfully.");
        }

        // ======================================================
        // CONSUME CREDIT NOTE
        // POST: api/CreditNotes/{id}/consume
        // ======================================================
        [HttpPost("{id}/consume")]
        public async Task<IActionResult> ConsumeCreditNote(
            int id,
            [FromBody] ConsumeCreditNoteDto dto)
        {
            var creditNote = await _context.CreditNotes
                .FirstOrDefaultAsync(x => x.CreditNoteId == id);

            if (creditNote == null)
                return NotFound("Credit Note not found.");

            // Validate Invoice
            var invoice = await _context.Invoices
                .FirstOrDefaultAsync(x => x.InvoiceId == dto.InvoiceId);

            if (invoice == null)
                return BadRequest("Invoice not found.");

            if (invoice.CustomerId != creditNote.CustomerId)
                return BadRequest("Invoice does not belong to the Credit Note customer.");

            if (invoice.IsCancelled)
                return BadRequest("Cannot apply a Credit Note to a cancelled invoice.");

            if (creditNote.Status == "Consumed")
            {
                return BadRequest("This Credit Note has already been fully consumed.");
            }

            if (creditNote.RemainingAmount <= 0)
            {
                return BadRequest("No remaining balance available.");
            }

            if (dto.Amount <= 0)
                return BadRequest("Consumption amount must be greater than zero.");

            if (dto.Amount > creditNote.RemainingAmount)
                return BadRequest("Consumption amount exceeds remaining balance.");
            // Update Credit Note
            creditNote.UsedAmount += dto.Amount;
            creditNote.RemainingAmount -= dto.Amount;
            creditNote.UpdatedAt = DateTime.UtcNow;

            // Apply Credit Note to Invoice Balance
            invoice.BalanceAmount -= dto.Amount;

            if (invoice.BalanceAmount < 0)
            {
                invoice.BalanceAmount = 0;
            }

            // Add Customer Ledger Entry
            _context.CustomerLedgers.Add(new CustomerLedger
            {
                CustomerId = creditNote.CustomerId,
                TransactionType = "Credit Note",
                TransactionId = creditNote.CreditNoteId,
                Debit = 0,
                Credit = dto.Amount,
                Balance = invoice.BalanceAmount,
                CreatedAt = DateTime.UtcNow
            });

            // Mark as fully consumed
            if (creditNote.RemainingAmount == 0)
            {
                creditNote.Status = "Consumed";
            }

            await _context.SaveChangesAsync();

            return Ok(new
            {
                Message = "Credit Note consumed successfully.",
                CreditNote = creditNote,
                InvoiceBalance = invoice.BalanceAmount
            });
        }
    }
}