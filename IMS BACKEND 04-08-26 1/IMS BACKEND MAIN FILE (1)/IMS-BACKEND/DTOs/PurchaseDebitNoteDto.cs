using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    public class CreatePurchaseDebitNoteDto
    {
        [Required]
        public int ReturnId { get; set; }

        [Required]
        public int SupplierId { get; set; }

        [Required]
        public DateTime IssueDate { get; set; }

        [Required]
        [Range(0.01, double.MaxValue, ErrorMessage = "Amount must be greater than zero.")]
        public decimal Amount { get; set; }

        [Range(0, double.MaxValue)]
        public decimal TaxAmount { get; set; }

        public string? Reason { get; set; }

        public string? Notes { get; set; }
    }

    public class UpdatePurchaseDebitNoteDto
    {
        public DateTime? IssueDate { get; set; }
        public decimal? Amount { get; set; }
        public decimal? TaxAmount { get; set; }
        public string? Reason { get; set; }
        public string? Notes { get; set; }
        public string? Status { get; set; }
    }

    public class PurchaseDebitNoteListDto
    {
        public int DebitNoteId { get; set; }
        public string? DebitNoteNumber { get; set; }
        public int ReturnId { get; set; }
        public string? ReturnNumber { get; set; }
        public int? SupplierId { get; set; }
        public string? SupplierName { get; set; }
        public DateTime IssueDate { get; set; }
        public decimal Amount { get; set; }
        public decimal TaxAmount { get; set; }
        public decimal TotalAmount { get; set; }
        public decimal Applied { get; set; }
        public decimal Balance { get; set; }
        public string? Status { get; set; }
    }

    public class PurchaseDebitNoteDetailDto : PurchaseDebitNoteListDto
    {
        public string? Reason { get; set; }
        public string? Notes { get; set; }
        public string? CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
    }
}
