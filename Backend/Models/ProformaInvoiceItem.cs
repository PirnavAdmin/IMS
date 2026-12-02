using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("proforma_invoice_items")]
    public class ProformaInvoiceItem
    {
        [Key]
        [Column("id")]
        public int Id { get; set; }

        [Column("proforma_id")]
        public int ProformaId { get; set; }

        [Column("product_id")]
        public int ProductId { get; set; }

        [Column("variant_id")]
        public int? VariantId { get; set; }

        [Column("quantity")]
        public decimal Quantity { get; set; }

        [Column("price")]
        public decimal Price { get; set; }

        [Column("discount_percent")]
        public decimal DiscountPercent { get; set; }

        [Column("discount_amount")]
        public decimal DiscountAmount { get; set; }

        [Column("tax_percent")]
        public decimal TaxPercent { get; set; }

        [Column("tax_amount")]
        public decimal TaxAmount { get; set; }

        [Column("total")]
        public decimal Total { get; set; }

        [Column("unit")]
        [MaxLength(64)]
        public string? Unit { get; set; }

        [Column("hsn")]
        [MaxLength(64)]
        public string? Hsn { get; set; }

        [ForeignKey("ProformaId")]
        public ProformaInvoice? ProformaInvoice { get; set; }

        [ForeignKey("ProductId")]
        public Product? Product { get; set; }
    }
}
