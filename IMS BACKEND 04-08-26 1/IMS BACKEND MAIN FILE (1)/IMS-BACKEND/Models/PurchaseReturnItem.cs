using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("purchase_return_items")]
    public class PurchaseReturnItem
    {
        [Key]
        [Column("item_id")]
        public int ItemId { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("product_id")]
        public int? ProductId { get; set; }

        [Column("variant_id")]
        public int? VariantId { get; set; }

        [Column("unit_id")]
        public int? UnitId { get; set; }

        /// <summary>Quantity received in GRN</summary>
        [Column("received_qty")]
        public decimal ReceivedQty { get; set; }

        /// <summary>Quantity already returned previously</summary>
        [Column("returned_qty")]
        public decimal ReturnedQty { get; set; }

        /// <summary>Available to return (received - already returned)</summary>
        [Column("available_qty")]
        public decimal AvailableQty { get; set; }

        /// <summary>Quantity being returned now</summary>
        [Column("return_qty")]
        public decimal ReturnQty { get; set; }

        [Column("unit_cost")]
        public decimal UnitCost { get; set; }

        [Column("tax_percent")]
        public decimal TaxPercent { get; set; }

        [Column("amount")]
        public decimal Amount { get; set; }

        /// <summary>
        /// Reason for this specific item return: Damaged on arrival | Defective | Wrong item | Expired | Quality issue | Other
        /// </summary>
        [Column("reason")]
        public string? Reason { get; set; }

        /// <summary>
        /// Condition: Damaged | Good | Unopened | Partially Damaged
        /// </summary>
        [Column("condition")]
        public string? Condition { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        // Navigation
        public virtual PurchaseReturn? PurchaseReturn { get; set; }
        public virtual Product? Product { get; set; }
    }
}
