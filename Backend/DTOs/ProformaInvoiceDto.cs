namespace IMSBackend.DTOs
{
    public class ProformaInvoiceDto
    {
        public string? InvoiceType { get; set; }

        public int? CustomerId { get; set; }

        public string? CustomerName { get; set; }

        public string? CustomerMobile { get; set; }

        public string? CustomerEmail { get; set; }

        public string? BillingAddress { get; set; }

        public string? BusinessName { get; set; }

        public string? BusinessOwnerName { get; set; }

        public string? BusinessMobile { get; set; }

        public string? BusinessEmail { get; set; }

        public string? BusinessAddress { get; set; }

        public string? BusinessGstNumber { get; set; }

        public int? WarehouseId { get; set; }

        public DateTime? ProformaDate { get; set; }

        public DateTime? InvoiceDate { get; set; }

        public string? Notes { get; set; }

        public List<ProformaInvoiceItemDto> Items { get; set; } = new();
    }

    public class ProformaInvoiceItemDto
    {
        public int ProductId { get; set; }

        public int? VariantId { get; set; }

        public decimal Quantity { get; set; }

        public decimal Price { get; set; }

        public decimal DiscountPercent { get; set; }

        public decimal DiscountAmount { get; set; }

        public decimal TaxPercent { get; set; }

        public decimal TaxAmount { get; set; }

        public string? Unit { get; set; }

        public string? Hsn { get; set; }
    }
}
