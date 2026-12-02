using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("proforma_invoices")]
    public class ProformaInvoice
    {
        [Key]
        [Column("proforma_id")]
        public int ProformaId { get; set; }

        [Column("proforma_uuid")]
        [MaxLength(36)]
        public string ProformaUuid { get; set; } = Guid.NewGuid().ToString("D");

        [Column("invoice_type")]
        [MaxLength(20)]
        public string InvoiceType { get; set; } = "PROFORMA";

        [Column("customer_id")]
        public int? CustomerId { get; set; }

        [Column("warehouse_id")]
        public int? WarehouseId { get; set; }

        [Column("business_name")]
        public string? BusinessName { get; set; }

        [Column("business_owner_name")]
        public string? BusinessOwnerName { get; set; }

        [Column("business_mobile")]
        public string? BusinessMobile { get; set; }

        [Column("business_email")]
        public string? BusinessEmail { get; set; }

        [Column("business_address")]
        public string? BusinessAddress { get; set; }

        [Column("business_gst_number")]
        public string? BusinessGstNumber { get; set; }

        [Column("customer_name")]
        public string? CustomerName { get; set; }

        [Column("customer_mobile")]
        public string? CustomerMobile { get; set; }

        [Column("customer_email")]
        public string? CustomerEmail { get; set; }

        [Column("billing_address")]
        public string? BillingAddress { get; set; }

        [Column("proforma_date")]
        public DateTime ProformaDate { get; set; }

        [Column("status")]
        [MaxLength(32)]
        public string Status { get; set; } = "Active";

        [Column("subtotal")]
        public decimal Subtotal { get; set; }

        [Column("discount_total")]
        public decimal DiscountTotal { get; set; }

        [Column("tax_total")]
        public decimal TaxTotal { get; set; }

        [Column("total_amount")]
        public decimal TotalAmount { get; set; }

        [Column("notes")]
        public string? Notes { get; set; }

        [Column("converted_invoice_id")]
        public int? ConvertedInvoiceId { get; set; }

        [Column("converted_at")]
        public DateTime? ConvertedAt { get; set; }

        [Column("created_by")]
        public int? CreatedBy { get; set; }

        [Column("is_deleted")]
        public bool IsDeleted { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime UpdatedAt { get; set; }

        [ForeignKey("CustomerId")]
        public Customer? Customer { get; set; }

        [ForeignKey("WarehouseId")]
        public Warehouse? Warehouse { get; set; }

        [ForeignKey("ConvertedInvoiceId")]
        public Invoice? ConvertedInvoice { get; set; }

        public ICollection<ProformaInvoiceItem>? Items { get; set; }
    }
}
