using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace IMSBackend.Models
{
    [Table("return_attachments")]
    public class ReturnAttachment
    {
        [Key]
        [Column("return_attachment_id")]
        public int ReturnAttachmentId { get; set; }

        [Required]
        [Column("return_id")]
        public int ReturnId { get; set; }

        [Required]
        [Column("original_file_name")]
        public string OriginalFileName { get; set; } = string.Empty;

        [Required]
        [Column("stored_file_name")]
        public string StoredFileName { get; set; } = string.Empty;

        [Required]
        [Column("file_path")]
        public string FilePath { get; set; } = string.Empty;

        [Column("file_size")]
        public long? FileSize { get; set; }

        [Column("content_type")]
        public string? ContentType { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; }

        [Column("updated_at")]
        public DateTime UpdatedAt { get; set; }

        // Navigation Property
        [ForeignKey(nameof(ReturnId))]
        public virtual SalesReturn? SalesReturn { get; set; }
    }
}