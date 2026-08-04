using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    // ─────────────────────────────────────────────
    // CREATE / UPDATE DTOs
    // ─────────────────────────────────────────────

    public class CreatePurchaseReturnInspectionDto
    {
        [Required]
        public int ReturnId { get; set; }

        [Required]
        public string InspectorName { get; set; } = string.Empty;

        [Required]
        public DateTime InspectionDate { get; set; }

        /// <summary>Good | Damaged | Unopened | Partially Damaged</summary>
        [Required]
        public string Condition { get; set; } = string.Empty;

        /// <summary>Approved for return | Rejected | Pending</summary>
        public string? Result { get; set; }

        /// <summary>Exchange | Refund | Replacement | Dispose</summary>
        public string? RecommendedAction { get; set; }

        public string? Notes { get; set; }
    }

    public class UpdatePurchaseReturnInspectionDto
    {
        public string? InspectorName { get; set; }
        public DateTime? InspectionDate { get; set; }
        public string? Condition { get; set; }
        public string? Result { get; set; }
        public string? RecommendedAction { get; set; }
        public string? Notes { get; set; }
        public string? Status { get; set; }
    }

    // ─────────────────────────────────────────────
    // RESPONSE DTOs
    // ─────────────────────────────────────────────

    public class PurchaseReturnInspectionListDto
    {
        public int InspectionId { get; set; }
        public string? InspectionNumber { get; set; }
        public int ReturnId { get; set; }
        public string? ReturnNumber { get; set; }
        public int? SupplierId { get; set; }
        public string? SupplierName { get; set; }
        public int? ProductId { get; set; }
        public string? ProductName { get; set; }
        public int Quantity { get; set; }
        public string? InspectorName { get; set; }
        public DateTime InspectionDate { get; set; }
        public string? Condition { get; set; }
        public string? Result { get; set; }
        public string? RecommendedAction { get; set; }
        public string? Status { get; set; }
    }

    public class PurchaseReturnInspectionDetailDto : PurchaseReturnInspectionListDto
    {
        public string? Notes { get; set; }
        public string? CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
    }
}
