using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("invoices")]
    public class Invoice
    {
        [Key]
        [Column("invoice_id")]
        public int InvoiceId { get; set; }

        [Column("so_id")]
        public int? SoId { get; set; }

        [Column("customer_id")]
        public int? CustomerId { get; set; }

        // =========================================================
        // WAREHOUSE
        // null = All Warehouses
        // value = specific warehouse
        // =========================================================
        [Column("warehouse_id")]
        public int? WarehouseId { get; set; }

        [Column("invoice_type")]
        public string InvoiceType { get; set; } = "SALES";

        // =========================================================
        // BUSINESS DETAILS SNAPSHOT
        // =========================================================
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

        // =========================================================
        // CUSTOMER DETAILS SNAPSHOT
        // =========================================================
        [Column("customer_name")]
        public string? CustomerName { get; set; }

        [Column("customer_mobile")]
        public string? CustomerMobile { get; set; }

        [Column("billing_address")]
        public string? BillingAddress { get; set; }

        [Column("notes")]
        public string? Notes { get; set; }

        [Column("proforma_invoice_id")]
        public int? ProformaInvoiceId { get; set; }

        [Column("invoice_number")]
        public string? InvoiceNumber { get; set; }

        [Column("invoice_date")]
        public DateTime? InvoiceDate { get; set; }

        [Column("due_date")]
        public DateTime? DueDate { get; set; }

        [Column("status")]
        public string? Status { get; set; }

        [Column("total_amount")]
        public decimal TotalAmount { get; set; }

        [Column("paid_amount")]
        public decimal PaidAmount { get; set; }

        [Column("balance_amount")]
        public decimal BalanceAmount { get; set; }

        [Column("is_cancelled")]
        public bool IsCancelled { get; set; }

        [Column("cancelled_at")]
        public DateTime? CancelledAt { get; set; }

        [Column("cancellation_reason")]
        public string? CancellationReason { get; set; }

        // =========================
        // NAVIGATION PROPERTIES
        // =========================

        [ForeignKey("CustomerId")]
        public Customer? Customer { get; set; }

        [ForeignKey("WarehouseId")]
        public Warehouse? Warehouse { get; set; }

        public ICollection<InvoiceItem>? InvoiceItems { get; set; }
    }
}