using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    /// <summary>
    /// Supplier Exchange record: maps a purchase return to the replacement product sent by supplier.
    /// Screen: Supplier Exchanges (PEX-XXXXX)
    /// </summary>
    [Table("supplier_exchanges")]
    public class SupplierExchange
    {
        [Key]
        [Column("exchange_id")]
        public int ExchangeId { get; set; }

        [Column("exchange_number")]
        public string? ExchangeNumber { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("supplier_id")]
        public int? SupplierId { get; set; }

        [Column("original_product_id")]
        public int? OriginalProductId { get; set; }

        [Column("replacement_product_id")]
        public int? ReplacementProductId { get; set; }

        [Column("quantity")]
        public int Quantity { get; set; }

        [Column("expected_date")]
        public DateTime? ExpectedDate { get; set; }

        [Column("received_date")]
        public DateTime? ReceivedDate { get; set; }

        /// <summary>Requested | Supplier Accepted | Fully Received | Partially Received | Rejected</summary>
        [Column("status")]
        public string Status { get; set; } = "Requested";

        [Column("notes")]
        public string? Notes { get; set; }

        [Column("created_by")]
        public string? CreatedBy { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime? UpdatedAt { get; set; }

        // Navigation
        public virtual PurchaseReturn? PurchaseReturn { get; set; }
        public virtual Supplier? Supplier { get; set; }
        public virtual Product? OriginalProduct { get; set; }
        public virtual Product? ReplacementProduct { get; set; }
    }
}
