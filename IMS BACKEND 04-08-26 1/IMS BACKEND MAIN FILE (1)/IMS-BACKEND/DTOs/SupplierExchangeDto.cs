using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    // ─────────────────────────────────────────────
    // CREATE / UPDATE DTOs
    // ─────────────────────────────────────────────

    public class CreateSupplierExchangeDto
    {
        [Required]
        public int ReturnId { get; set; }

        [Required]
        public int SupplierId { get; set; }

        [Required]
        public int OriginalProductId { get; set; }

        [Required]
        public int ReplacementProductId { get; set; }

        [Required]
        [Range(1, int.MaxValue, ErrorMessage = "Quantity must be at least 1.")]
        public int Quantity { get; set; }

        public DateTime? ExpectedDate { get; set; }

        public string? Notes { get; set; }
    }

    public class UpdateSupplierExchangeDto
    {
        public int? ReplacementProductId { get; set; }
        public int? Quantity { get; set; }
        public DateTime? ExpectedDate { get; set; }
        public DateTime? ReceivedDate { get; set; }
        public string? Status { get; set; }
        public string? Notes { get; set; }
    }

    // ─────────────────────────────────────────────
    // RESPONSE DTOs
    // ─────────────────────────────────────────────

    public class SupplierExchangeListDto
    {
        public int ExchangeId { get; set; }
        public string? ExchangeNumber { get; set; }
        public int ReturnId { get; set; }
        public string? ReturnNumber { get; set; }
        public int? SupplierId { get; set; }
        public string? SupplierName { get; set; }
        public int? OriginalProductId { get; set; }
        public string? OriginalProductName { get; set; }
        public int? ReplacementProductId { get; set; }
        public string? ReplacementProductName { get; set; }
        public int Quantity { get; set; }
        public DateTime? ExpectedDate { get; set; }
        public DateTime? ReceivedDate { get; set; }
        public string? Status { get; set; }
    }

    public class SupplierExchangeDetailDto : SupplierExchangeListDto
    {
        public string? Notes { get; set; }
        public string? CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
    }
}
