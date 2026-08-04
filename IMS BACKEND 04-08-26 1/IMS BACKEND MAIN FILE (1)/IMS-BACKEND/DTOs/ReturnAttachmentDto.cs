using Microsoft.AspNetCore.Http;
using System;

namespace IMSBackend.DTOs.ReturnAttachments
{
    public class ReturnAttachmentDto
    {
        public int ReturnAttachmentId { get; set; }

        public int ReturnId { get; set; }

        public IFormFile? File { get; set; }

        public string? OriginalFileName { get; set; }

        public string? StoredFileName { get; set; }

        public string? FilePath { get; set; }

        public long? FileSize { get; set; }

        public string? ContentType { get; set; }

        public DateTime CreatedAt { get; set; }
    }
}