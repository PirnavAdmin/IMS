using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs.CreditNotes
{
    public class ConsumeCreditNoteDto
    {
        [Required]
        public int InvoiceId { get; set; }

        [Required]
        [Range(0.01, double.MaxValue, ErrorMessage = "Amount must be greater than zero.")]
        public decimal Amount { get; set; }

        public string? Remarks { get; set; }
    }
}