using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    public class CreatePurchaseReturnShipmentDto
    {
        [Required]
        public int ReturnId { get; set; }

        public int? SupplierId { get; set; }

        public int? WarehouseId { get; set; }

        public string? CarrierName { get; set; }

        public string? TrackingNumber { get; set; }

        public DateTime? ShipmentDate { get; set; }

        public DateTime? ExpectedDeliveryDate { get; set; }

        public int? Packages { get; set; }
        public decimal? Qty { get; set; }
        public decimal? Freight { get; set; }

        public string? Notes { get; set; }
    }

    public class UpdatePurchaseReturnShipmentDto
    {
        public string? CarrierName { get; set; }
        public string? TrackingNumber { get; set; }
        public DateTime? ShipmentDate { get; set; }
        public DateTime? ExpectedDeliveryDate { get; set; }
        public DateTime? DeliveredDate { get; set; }
        public string? Status { get; set; }
        public int? Packages { get; set; }
        public decimal? Qty { get; set; }
        public decimal? Freight { get; set; }
        public string? Notes { get; set; }
    }

    public class PurchaseReturnShipmentListDto
    {
        public int ShipmentId { get; set; }
        public string? ShipmentNumber { get; set; }
        public int ReturnId { get; set; }
        public string? ReturnNumber { get; set; }
        public int? SupplierId { get; set; }
        public string? SupplierName { get; set; }
        public int? WarehouseId { get; set; }
        public string? WarehouseName { get; set; }
        public string? CarrierName { get; set; }
        public string? TrackingNumber { get; set; }
        public DateTime? ShipmentDate { get; set; }
        public DateTime? ExpectedDeliveryDate { get; set; }
        public DateTime? DeliveredDate { get; set; }
        public int? Packages { get; set; }
        public decimal? Qty { get; set; }
        public decimal? Freight { get; set; }
        public string? Status { get; set; }
    }

    public class PurchaseReturnShipmentDetailDto : PurchaseReturnShipmentListDto
    {
        public string? Notes { get; set; }
        public string? CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
    }
}
