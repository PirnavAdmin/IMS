using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    // ─────────────────────────────────────────────
    // CREATE / UPDATE DTOs
    // ─────────────────────────────────────────────

    public class CreatePurchaseReturnDto
    {
        [Required]
        public DateTime ReturnDate { get; set; }

        [Required]
        public string ReturnType { get; set; } = string.Empty; // Exchange | Replacement | Refund | Supplier Credit

        [Required]
        public int SupplierId { get; set; }

        public int? PoId { get; set; }

        [Required]
        public int GrnId { get; set; }

        [Required]
        public int WarehouseId { get; set; }

        [Required]
        public string ReturnReason { get; set; } = string.Empty;

        public string? ReferenceNumber { get; set; }

        public string? Remarks { get; set; }

        [Required]
        [MinLength(1, ErrorMessage = "At least one return item is required.")]
        public List<CreatePurchaseReturnItemDto> Items { get; set; } = new();
    }

    public class CreatePurchaseReturnItemDto
    {
        [Required]
        public int ProductId { get; set; }

        public int? VariantId { get; set; }

        public int? UnitId { get; set; }

        [Required]
        [Range(0.01, double.MaxValue, ErrorMessage = "Return quantity must be greater than zero.")]
        public decimal ReturnQty { get; set; }

        [Required]
        [Range(0, double.MaxValue)]
        public decimal UnitCost { get; set; }

        [Range(0, 100)]
        public decimal TaxPercent { get; set; }

        public string? Reason { get; set; }

        public string? Condition { get; set; }
    }

    public class UpdatePurchaseReturnDto
    {
        public DateTime? ReturnDate { get; set; }
        public string? ReturnType { get; set; }
        public string? ReturnReason { get; set; }
        public string? ReferenceNumber { get; set; }
        public string? Remarks { get; set; }
        public List<CreatePurchaseReturnItemDto>? Items { get; set; }
    }

    // ─────────────────────────────────────────────
    // RESPONSE DTOs
    // ─────────────────────────────────────────────

    public class PurchaseReturnListDto
    {
        public int ReturnId { get; set; }
        public string? ReturnNumber { get; set; }
        public int? GrnId { get; set; }
        public string? GrnNumber { get; set; }
        public int? PoId { get; set; }
        public string? PoNumber { get; set; }
        public int? SupplierId { get; set; }
        public string? SupplierName { get; set; }
        public DateTime ReturnDate { get; set; }
        public string? ReturnType { get; set; }
        public int ItemCount { get; set; }
        public decimal TotalReturnAmount { get; set; }
        public string? Status { get; set; }
        public string? CreatedBy { get; set; }
    }

    public class PurchaseReturnDetailDto
    {
        public int ReturnId { get; set; }
        public string? ReturnNumber { get; set; }
        public int? GrnId { get; set; }
        public string? GrnNumber { get; set; }
        public int? PoId { get; set; }
        public string? PoNumber { get; set; }
        public int? SupplierId { get; set; }
        public string? SupplierName { get; set; }
        public int? WarehouseId { get; set; }
        public string? WarehouseName { get; set; }
        public DateTime ReturnDate { get; set; }
        public string? ReturnType { get; set; }
        public string? ReturnReason { get; set; }
        public string? ReferenceNumber { get; set; }
        public string? Remarks { get; set; }
        public decimal Subtotal { get; set; }
        public decimal TaxReversal { get; set; }
        public decimal TotalReturnAmount { get; set; }
        public string? Status { get; set; }
        public string? CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; }
        public List<PurchaseReturnItemDto> Items { get; set; } = new();
        public List<PurchaseReturnAttachmentDto> Attachments { get; set; } = new();
    }

    public class PurchaseReturnItemDto
    {
        public int ItemId { get; set; }
        public int? ProductId { get; set; }
        public string? ProductName { get; set; }
        public int? VariantId { get; set; }
        public int? UnitId { get; set; }
        public string? UnitName { get; set; }
        public decimal ReceivedQty { get; set; }
        public decimal ReturnedQty { get; set; }
        public decimal AvailableQty { get; set; }
        public decimal ReturnQty { get; set; }
        public decimal UnitCost { get; set; }
        public decimal TaxPercent { get; set; }
        public decimal Amount { get; set; }
        public string? Reason { get; set; }
        public string? Condition { get; set; }
    }

    public class PurchaseReturnAttachmentDto
    {
        public int AttachmentId { get; set; }
        public string? FileName { get; set; }
        public string? FilePath { get; set; }
        public string? FileType { get; set; }
        public long? FileSize { get; set; }
        public string? UploadedBy { get; set; }
        public DateTime UploadedAt { get; set; }
    }

    // ─────────────────────────────────────────────
    // STATUS UPDATE DTO
    // ─────────────────────────────────────────────

    public class UpdatePurchaseReturnStatusDto
    {
        [Required]
        public string Status { get; set; } = string.Empty; // Approved | Rejected | Dispatched | Completed
        public string? Remarks { get; set; }
    }
}
