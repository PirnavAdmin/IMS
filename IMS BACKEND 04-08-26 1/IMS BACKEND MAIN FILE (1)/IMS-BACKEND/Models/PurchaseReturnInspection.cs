using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    /// <summary>
    /// Inspection record for a purchased item being returned.
    /// Screen: Purchase Return Inspections (PIN-XXXXX)
    /// </summary>
    [Table("purchase_return_inspections")]
    public class PurchaseReturnInspection
    {
        [Key]
        [Column("inspection_id")]
        public int InspectionId { get; set; }

        [Column("inspection_number")]
        public string? InspectionNumber { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("product_id")]
        public int? ProductId { get; set; }

        [Column("supplier_id")]
        public int? SupplierId { get; set; }

        [Column("quantity")]
        public int Quantity { get; set; }

        [Column("inspector_name")]
        public string? InspectorName { get; set; }

        [Column("inspection_date")]
        public DateTime InspectionDate { get; set; }

        /// <summary>Good | Damaged | Unopened | Partially Damaged</summary>
        [Column("condition")]
        public string? Condition { get; set; }

        /// <summary>Approved for return | Rejected | Pending</summary>
        [Column("result")]
        public string? Result { get; set; }

        /// <summary>Exchange | Refund | Replacement | Dispose</summary>
        [Column("recommended_action")]
        public string? RecommendedAction { get; set; }

        [Column("notes")]
        public string? Notes { get; set; }

        /// <summary>Completed | Pending | In Progress</summary>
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
        public virtual Product? Product { get; set; }
        public virtual Supplier? Supplier { get; set; }
    }
}
