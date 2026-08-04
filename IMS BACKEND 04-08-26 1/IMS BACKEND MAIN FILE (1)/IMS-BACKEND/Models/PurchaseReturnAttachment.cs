using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("purchase_return_attachments")]
    public class PurchaseReturnAttachment
    {
        [Key]
        [Column("attachment_id")]
        public int AttachmentId { get; set; }

        [Column("return_id")]
        public int ReturnId { get; set; }

        [Column("file_name")]
        public string? FileName { get; set; }

        [Column("file_path")]
        public string? FilePath { get; set; }

        [Column("file_type")]
        public string? FileType { get; set; }

        [Column("file_size")]
        public long? FileSize { get; set; }

        [Column("uploaded_by")]
        public string? UploadedBy { get; set; }

        [Column("uploaded_at")]
        public DateTime UploadedAt { get; set; }

        // Navigation
        public virtual PurchaseReturn? PurchaseReturn { get; set; }
    }
}
