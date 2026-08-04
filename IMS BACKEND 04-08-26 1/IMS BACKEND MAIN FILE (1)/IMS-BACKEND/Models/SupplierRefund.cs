using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    /// <summary>
    /// Supplier Refund: tracks money refunded by supplier for returned/defective goods.
    /// </summary>
    [Table("supplier_refunds")]
    public class SupplierRefund
    {
        [Key]
        [Column("refund_id")]
        public int RefundId { get; set; }

        [Column("refund_number")]
        public string? RefundNumber { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("supplier_id")]
        public int? SupplierId { get; set; }

        [Column("debit_note_id")]
        public int? DebitNoteId { get; set; }

        [Column("refund_date")]
        public DateTime RefundDate { get; set; }

        [Column("amount")]
        public decimal Amount { get; set; }

        /// <summary>Bank Transfer | Cheque | Cash | Credit Note | Adjustment</summary>
        [Column("refund_method")]
        public string? RefundMethod { get; set; }

        [Column("reference_number")]
        public string? ReferenceNumber { get; set; }

        [Column("notes")]
        public string? Notes { get; set; }

        /// <summary>Pending | Received | Partially Received | Failed</summary>
        [Column("status")]
        public string Status { get; set; } = "Pending";

        [Column("created_by")]
        public string? CreatedBy { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime? UpdatedAt { get; set; }

        // Navigation
        public virtual PurchaseReturn? PurchaseReturn { get; set; }
        public virtual Supplier? Supplier { get; set; }
        public virtual PurchaseDebitNote? DebitNote { get; set; }
    }
}
