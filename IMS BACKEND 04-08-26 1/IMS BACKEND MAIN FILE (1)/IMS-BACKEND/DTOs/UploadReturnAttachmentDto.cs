using Microsoft.AspNetCore.Http;
using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs.ReturnAttachments
{
    public class UploadReturnAttachmentDto
    {
        [Required]
        public IFormFile File { get; set; } = null!;
    }
}