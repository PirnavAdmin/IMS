using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("purchase_returns")]
    public class PurchaseReturn
    {
        [Key]
        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("return_number")]
        public string? ReturnNumber { get; set; }

        [Column("grn_id")]
        public int? GrnId { get; set; }

        [Column("po_id")]
        public int? PoId { get; set; }

        [Column("supplier_id")]
        public int? SupplierId { get; set; }

        [Column("warehouse_id")]
        public int? WarehouseId { get; set; }

        [Column("return_date")]
        public DateTime ReturnDate { get; set; }

        /// <summary>
        /// Exchange | Replacement | Refund | Supplier Credit
        /// </summary>
        [Column("return_type")]
        public string? ReturnType { get; set; }

        [Column("return_reason")]
        public string? ReturnReason { get; set; }

        [Column("reference_number")]
        public string? ReferenceNumber { get; set; }

        [Column("remarks")]
        public string? Remarks { get; set; }

        [Column("subtotal")]
        public decimal Subtotal { get; set; }

        [Column("tax_reversal")]
        public decimal TaxReversal { get; set; }

        [Column("total_return_amount")]
        public decimal TotalReturnAmount { get; set; }

        /// <summary>
        /// Draft | Pending Approval | Approved | Dispatched | Completed | Rejected
        /// </summary>
        [Column("status")]
        public string Status { get; set; } = "Draft";

        [Column("created_by")]
        public string? CreatedBy { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime? UpdatedAt { get; set; }

        [Column("approved_by")]
        public string? ApprovedBy { get; set; }

        [Column("approved_at")]
        public DateTime? ApprovedAt { get; set; }

        [Column("rejected_by")]
        public string? RejectedBy { get; set; }

        [Column("rejected_at")]
        public DateTime? RejectedAt { get; set; }

        [Column("dispatched_by")]
        public string? DispatchedBy { get; set; }

        [Column("dispatched_at")]
        public DateTime? DispatchedAt { get; set; }

        [Column("is_deleted")]
        public bool IsDeleted { get; set; } = false;

        // Navigation
        public virtual ICollection<PurchaseReturnItem> Items { get; set; } = new List<PurchaseReturnItem>();
        public virtual ICollection<PurchaseReturnAttachment> Attachments { get; set; } = new List<PurchaseReturnAttachment>();
    }
}
