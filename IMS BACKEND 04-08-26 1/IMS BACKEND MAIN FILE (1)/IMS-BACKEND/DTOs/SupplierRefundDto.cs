using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    public class CreateSupplierRefundDto
    {
        [Required]
        public int ReturnId { get; set; }

        [Required]
        public int SupplierId { get; set; }

        public int? DebitNoteId { get; set; }

        [Required]
        public DateTime RefundDate { get; set; }

        [Required]
        [Range(0.01, double.MaxValue, ErrorMessage = "Refund amount must be greater than zero.")]
        public decimal Amount { get; set; }

        /// <summary>Bank Transfer | Cheque | Cash | Credit Note | Adjustment</summary>
        public string? RefundMethod { get; set; }

        public string? ReferenceNumber { get; set; }

        public string? Notes { get; set; }
    }

    public class UpdateSupplierRefundDto
    {
        public DateTime? RefundDate { get; set; }
        public decimal? Amount { get; set; }
        public string? RefundMethod { get; set; }
        public string? ReferenceNumber { get; set; }
        public string? Notes { get; set; }
        public string? Status { get; set; }
    }

    public class SupplierRefundListDto
    {
        public int RefundId { get; set; }
        public string? RefundNumber { get; set; }
        public int ReturnId { get; set; }
        public string? ReturnNumber { get; set; }
        public int? SupplierId { get; set; }
        public string? SupplierName { get; set; }
        public int? DebitNoteId { get; set; }
        public string? DebitNoteNumber { get; set; }
        public DateTime RefundDate { get; set; }
        public decimal Amount { get; set; }
        public string? RefundMethod { get; set; }
        public string? ReferenceNumber { get; set; }
        public string? Status { get; set; }
    }

    public class SupplierRefundDetailDto : SupplierRefundListDto
    {
        public string? Notes { get; set; }
        public string? CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
    }
}
