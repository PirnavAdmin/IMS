using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("refunds")]
    public class Refund
    {
        [Key]
        [Column("refund_id")]
        public int RefundId { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("customer_id")]
        public int CustomerId { get; set; }

        [Column("refund_reference")]
        public string RefundReference { get; set; } = string.Empty;

        [Column("refund_method")]
        public string RefundMethod { get; set; } = string.Empty;

        [Column("refund_date")]
        public DateTime RefundDate { get; set; }

        [Column("amount")]
        public decimal Amount { get; set; }

        [Column("status")]
        public string Status { get; set; } = "Pending";

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime? UpdatedAt { get; set; }
    }
}