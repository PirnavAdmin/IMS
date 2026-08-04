using IMSBackend.Contracts;
using IMSBackend.Data;
using IMSBackend.DTOs.ReturnAttachments;
using IMSBackend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [ApiController]
    [Route("api/SalesReturns")]
    [Tags("SalesReturns")]
    public class ReturnAttachmentsController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly IWebHostEnvironment _environment;
        private readonly ILogger<ReturnAttachmentsController> _logger;

        public ReturnAttachmentsController(
            AppDbContext context,
            IWebHostEnvironment environment,
            ILogger<ReturnAttachmentsController> logger)
        {
            _context = context;
            _environment = environment;
            _logger = logger;
        }
        [HttpPost("{returnId:int}/attachments")]
        public async Task<IActionResult> UploadAttachment(
    int returnId,
    [FromForm] UploadReturnAttachmentDto dto,
    CancellationToken cancellationToken)
        {
            try
            {
                var salesReturn = await _context.SalesReturns
                    .FirstOrDefaultAsync(x => x.ReturnId == returnId, cancellationToken);

                if (salesReturn == null)
                {
                    return NotFound(ApiResponse<object>.Fail(
                        "Sales Return not found.",
                        traceId: HttpContext.TraceIdentifier));
                }

                if (dto.File == null || dto.File.Length == 0)
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "Please select a file.",
                        traceId: HttpContext.TraceIdentifier));
                }

                const long maxFileSize = 5 * 1024 * 1024; // 5 MB

                if (dto.File.Length > maxFileSize)
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "File size cannot exceed 5 MB.",
                        traceId: HttpContext.TraceIdentifier));
                }

                var allowedExtensions = new[]
                {
    ".jpg",
    ".jpeg",
    ".png",
    ".pdf",
    ".doc",
    ".docx"
};

                var extension = Path.GetExtension(dto.File.FileName).ToLowerInvariant();

                if (!allowedExtensions.Contains(extension))
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "Only JPG, PNG, PDF, DOC and DOCX files are allowed.",
                        traceId: HttpContext.TraceIdentifier));
                }

                var uploadFolder = Path.Combine(_environment.WebRootPath, "uploads", "returns");

                if (!Directory.Exists(uploadFolder))
                {
                    Directory.CreateDirectory(uploadFolder);
                }

                var storedFileName = $"{Guid.NewGuid()}_{Path.GetFileName(dto.File.FileName)}";

                var filePath = Path.Combine(uploadFolder, storedFileName);

                await using (var stream = new FileStream(filePath, FileMode.Create))
                {
                    await dto.File.CopyToAsync(stream, cancellationToken);
                }

                var attachment = new Models.ReturnAttachment
                {
                    ReturnId = returnId,
                    OriginalFileName = dto.File.FileName,
                    StoredFileName = storedFileName,
                    FilePath = Path.Combine("uploads", "returns", storedFileName).Replace("\\", "/"),
                    FileSize = dto.File.Length,
                    ContentType = dto.File.ContentType,
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.ReturnAttachments.Add(attachment);
                await _context.SaveChangesAsync(cancellationToken);

                return Ok(ApiResponse<object>.Ok(
                    attachment,
                    "Attachment uploaded successfully.",
                    HttpContext.TraceIdentifier));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, ex.Message);

                return StatusCode(500,
                    ApiResponse<object>.Fail(
                        ex.Message,
                        traceId: HttpContext.TraceIdentifier));
            }
        }
        // ======================================================
        // Get Attachments
        // GET: api/SalesReturns/{returnId}/attachments
        // ======================================================
        [HttpGet("{returnId:int}/attachments")]
        public async Task<IActionResult> GetAttachments(
            int returnId,
            CancellationToken cancellationToken)
        {
            var salesReturn = await _context.SalesReturns
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.ReturnId == returnId, cancellationToken);

            if (salesReturn == null)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Sales Return not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var attachments = await _context.ReturnAttachments
                .AsNoTracking()
                .Where(x => x.ReturnId == returnId)
                .OrderByDescending(x => x.CreatedAt)
                .Select(x => new
                {
                    x.ReturnAttachmentId,
                    x.ReturnId,
                    x.OriginalFileName,
                    x.StoredFileName,
                    x.FilePath,
                    x.FileSize,
                    x.ContentType,
                    x.CreatedAt
                })
                .ToListAsync(cancellationToken);

            return Ok(ApiResponse<object>.Ok(
                attachments,
                traceId: HttpContext.TraceIdentifier));
        }
        // ======================================================
        // Download Attachment
        // GET: api/SalesReturns/attachments/{attachmentId}/download
        // ======================================================
        [HttpGet("attachments/{attachmentId:int}/download")]
        public async Task<IActionResult> DownloadAttachment(
            int attachmentId,
            CancellationToken cancellationToken)
        {
            var attachment = await _context.ReturnAttachments
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.ReturnAttachmentId == attachmentId, cancellationToken);

            if (attachment == null)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Attachment not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var fullPath = Path.Combine(
                _environment.WebRootPath,
                attachment.FilePath.Replace("/", Path.DirectorySeparatorChar.ToString()));

            if (!System.IO.File.Exists(fullPath))
            {
                return NotFound(ApiResponse<object>.Fail(
                    "File not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var bytes = await System.IO.File.ReadAllBytesAsync(fullPath, cancellationToken);

            return File(
                bytes,
                attachment.ContentType ?? "application/octet-stream",
                attachment.OriginalFileName);
        }
        // ======================================================
        // Delete Attachment
        // DELETE: api/SalesReturns/attachments/{attachmentId}
        // ======================================================
        [HttpDelete("attachments/{attachmentId:int}")]
        public async Task<IActionResult> DeleteAttachment(
            int attachmentId,
            CancellationToken cancellationToken)
        {
            try
            {
                var attachment = await _context.ReturnAttachments
                    .FirstOrDefaultAsync(x => x.ReturnAttachmentId == attachmentId, cancellationToken);

                if (attachment == null)
                {
                    return NotFound(ApiResponse<object>.Fail(
                        "Attachment not found.",
                        traceId: HttpContext.TraceIdentifier));
                }

                var fullPath = Path.Combine(
                    _environment.WebRootPath,
                    attachment.FilePath.Replace("/", Path.DirectorySeparatorChar.ToString()));

                if (System.IO.File.Exists(fullPath))
                {
                    System.IO.File.Delete(fullPath);
                }

                _context.ReturnAttachments.Remove(attachment);

                await _context.SaveChangesAsync(cancellationToken);

                return Ok(ApiResponse<object>.Ok(
                    true,
                    "Attachment deleted successfully.",
                    HttpContext.TraceIdentifier));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Delete attachment failed.");

                return StatusCode(500,
                    ApiResponse<object>.Fail(
                        ex.Message,
                        traceId: HttpContext.TraceIdentifier));
            }
        }

    }
}