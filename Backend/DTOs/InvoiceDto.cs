namespace IMSBackend.DTOs
{
    public class InvoiceDto
    {
        public int? SoId { get; set; }

        public int? CustomerId { get; set; }

        public string? CustomerName { get; set; }

        public string? CustomerMobile { get; set; }

        public string? BillingAddress { get; set; }

        public string? BusinessName { get; set; }

        public string? BusinessOwnerName { get; set; }

        public string? BusinessMobile { get; set; }

        public string? BusinessEmail { get; set; }

        public string? BusinessAddress { get; set; }

        public string? BusinessGstNumber { get; set; }

        // null = All Warehouses
        // value = selected warehouse ID
        public int? WarehouseId { get; set; }

        public string? InvoiceType { get; set; }

        public int? ProformaInvoiceId { get; set; }

        public string? Notes { get; set; }

        public DateTime? InvoiceDate { get; set; }

        public DateTime? DueDate { get; set; }

        public decimal PaidAmount { get; set; }

        public string? PaymentMethod { get; set; }

        public string? ReferenceNumber { get; set; }

        public List<InvoiceItemDto> Items { get; set; }
            = new();
    }
}