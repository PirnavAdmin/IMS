using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    /// <summary>
    /// Return Shipment: tracks the physical shipment of returned goods back to the supplier.
    /// </summary>
    [Table("purchase_return_shipments")]
    public class PurchaseReturnShipment
    {
        [Key]
        [Column("shipment_id")]
        public int ShipmentId { get; set; }

        [Column("shipment_number")]
        public string? ShipmentNumber { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("supplier_id")]
        public int? SupplierId { get; set; }

        [Column("warehouse_id")]
        public int? WarehouseId { get; set; }

        [Column("carrier_name")]
        public string? CarrierName { get; set; }

        [Column("tracking_number")]
        public string? TrackingNumber { get; set; }

        [Column("shipment_date")]
        public DateTime? ShipmentDate { get; set; }

        [Column("expected_delivery_date")]
        public DateTime? ExpectedDeliveryDate { get; set; }

        [Column("delivered_date")]
        public DateTime? DeliveredDate { get; set; }

        /// <summary>Pending | Dispatched | In Transit | Delivered | Failed</summary>
        [Column("status")]
        public string Status { get; set; } = "Pending";

        [Column("notes")]
        public string? Notes { get; set; }

        [Column("created_by")]
        public string? CreatedBy { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime? UpdatedAt { get; set; }

        [Column("packages")]
        public int? Packages { get; set; }

        [Column("qty")]
        public decimal? Qty { get; set; }

        [Column("freight")]
        public decimal? Freight { get; set; }

        // Navigation
        public virtual PurchaseReturn? PurchaseReturn { get; set; }
        public virtual Supplier? Supplier { get; set; }
        public virtual Warehouse? Warehouse { get; set; }
    }
}
