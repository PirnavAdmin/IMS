using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    /// <summary>
    /// Debit Note raised against a supplier for returned/defective goods.
    /// </summary>
    [Table("purchase_debit_notes")]
    public class PurchaseDebitNote
    {
        [Key]
        [Column("debit_note_id")]
        public int DebitNoteId { get; set; }

        [Column("debit_note_number")]
        public string? DebitNoteNumber { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("supplier_id")]
        public int? SupplierId { get; set; }

        [Column("issue_date")]
        public DateTime IssueDate { get; set; }

        [Column("amount")]
        public decimal Amount { get; set; }

        [Column("tax_amount")]
        public decimal TaxAmount { get; set; }

        [Column("total_amount")]
        public decimal TotalAmount { get; set; }

        [Column("reason")]
        public string? Reason { get; set; }

        [Column("notes")]
        public string? Notes { get; set; }

        /// <summary>Draft | Sent | Acknowledged | Settled | Cancelled</summary>
        [Column("status")]
        public string Status { get; set; } = "Draft";

        [Column("created_by")]
        public string? CreatedBy { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime? UpdatedAt { get; set; }

        // Navigation
        public virtual PurchaseReturn? PurchaseReturn { get; set; }
        public virtual Supplier? Supplier { get; set; }
    }
}
