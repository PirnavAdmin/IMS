using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class InspectionsController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly IWebHostEnvironment _environment;

        private readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png" };
        private const long MaxFileSize = 5 * 1024 * 1024;

        public InspectionsController(
            AppDbContext context,
            IWebHostEnvironment environment)
        {
            _context = context;
            _environment = environment;
        }

        // GET: api/Inspections
        [HttpGet]
        public async Task<IActionResult> GetInspections()
        {
            var inspections = await _context.Inspections
                .AsNoTracking()
                .OrderByDescending(x => x.InspectionId)
                .Select(x => new
                {
                    x.InspectionId,
                    x.ReturnId,
                    ReturnReference = $"RET-{x.ReturnId:000}",
                    x.InspectorName,
                    Inspector = x.InspectorName,
                    x.InspectionDate,
                    x.ProductCondition,
                    x.Decision,
                    x.FinalAction,
                    x.Remarks,
                    x.PhotoPath,
                    x.Status,
                    x.CreatedAt,
                    x.UpdatedAt
                })
                .ToListAsync();

            return Ok(inspections);
        }

        // GET: api/Inspections/5
        [HttpGet("{id}")]
        public async Task<IActionResult> GetInspection(int id)
        {
            var inspection = await _context.Inspections
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.InspectionId == id);

            if (inspection == null)
                return NotFound("Inspection not found.");

            return Ok(inspection);
        }

        // POST: api/Inspections
        [HttpPost]
        public async Task<IActionResult> CreateInspection([FromForm] InspectionDto dto)
        {
            try
            {
                if (dto.ReturnId <= 0)
                    return BadRequest("Valid Return Id is required.");

                if (string.IsNullOrWhiteSpace(dto.InspectorName))
                    return BadRequest("Inspector Name is required.");

                if (string.IsNullOrWhiteSpace(dto.ProductCondition))
                    return BadRequest("Product Condition is required.");

                if (string.IsNullOrWhiteSpace(dto.Decision))
                    return BadRequest("Decision is required.");

                if (string.IsNullOrWhiteSpace(dto.FinalAction))
                    return BadRequest("Final Action is required.");

                var salesReturn = await _context.SalesReturns
                    .AsNoTracking()
                    .FirstOrDefaultAsync(x => x.ReturnId == dto.ReturnId);

                if (salesReturn == null)
                    return NotFound("Sales Return not found.");

                bool inspectionExists = await _context.Inspections
                    .AsNoTracking()
                    .AnyAsync(x => x.ReturnId == dto.ReturnId);

                if (inspectionExists)
                    return BadRequest("Inspection already exists for this return.");

                string? photoPath = null;

                if (dto.Photo != null)
                {
                    var extension = Path.GetExtension(dto.Photo.FileName).ToLowerInvariant();

                    if (!AllowedExtensions.Contains(extension))
                        return BadRequest("Only JPG, JPEG and PNG files are allowed.");

                    if (dto.Photo.Length > MaxFileSize)
                        return BadRequest("Photo size cannot exceed 5 MB.");

                    var root = _environment.WebRootPath;

                    if (string.IsNullOrWhiteSpace(root))
                        root = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot");

                    var folder = Path.Combine(root, "uploads", "inspections");

                    if (!Directory.Exists(folder))
                        Directory.CreateDirectory(folder);

                    var fileName = $"{Guid.NewGuid()}{extension}";
                    var filePath = Path.Combine(folder, fileName);

                    using (var stream = new FileStream(filePath, FileMode.Create))
                    {
                        await dto.Photo.CopyToAsync(stream);
                    }

                    photoPath = "/uploads/inspections/" + fileName;
                }

                var inspection = new Inspection
                {
                    ReturnId = dto.ReturnId,
                    InspectorName = dto.InspectorName.Trim(),
                    InspectionDate = dto.InspectionDate,
                    ProductCondition = dto.ProductCondition.Trim(),
                    Decision = dto.Decision.Trim(),
                    FinalAction = dto.FinalAction.Trim(),
                    Remarks = dto.Remarks,
                    PhotoPath = photoPath,
                    Status = "Pending",
                    CreatedAt = DateTime.UtcNow
                };

                _context.Inspections.Add(inspection);
                await _context.SaveChangesAsync();

                return Ok(inspection);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Message = "An error occurred while creating inspection.",
                    Error = ex.Message
                });
            }
        }
        // PUT: api/Inspections/5
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateInspection(int id, [FromForm] InspectionDto dto)
        {
            try
            {
                var inspection = await _context.Inspections
                    .FirstOrDefaultAsync(x => x.InspectionId == id);

                if (inspection == null)
                    return NotFound("Inspection not found.");

                if (dto.ReturnId <= 0)
                    return BadRequest("Valid Return Id is required.");

                if (string.IsNullOrWhiteSpace(dto.InspectorName))
                    return BadRequest("Inspector Name is required.");

                if (string.IsNullOrWhiteSpace(dto.ProductCondition))
                    return BadRequest("Product Condition is required.");

                if (string.IsNullOrWhiteSpace(dto.Decision))
                    return BadRequest("Decision is required.");

                if (string.IsNullOrWhiteSpace(dto.FinalAction))
                    return BadRequest("Final Action is required.");

                var salesReturn = await _context.SalesReturns
                    .AsNoTracking()
                    .FirstOrDefaultAsync(x => x.ReturnId == dto.ReturnId);

                if (salesReturn == null)
                    return NotFound("Sales Return not found.");

                bool duplicateInspection = await _context.Inspections
                    .AsNoTracking()
                    .AnyAsync(x => x.ReturnId == dto.ReturnId &&
                                   x.InspectionId != id);

                if (duplicateInspection)
                    return BadRequest("Inspection already exists for this return.");

                inspection.ReturnId = dto.ReturnId;
                inspection.InspectorName = dto.InspectorName.Trim();
                inspection.InspectionDate = dto.InspectionDate;
                inspection.ProductCondition = dto.ProductCondition.Trim();
                inspection.Decision = dto.Decision.Trim();
                inspection.FinalAction = dto.FinalAction.Trim();
                inspection.Remarks = dto.Remarks;

                if (dto.Photo != null)
                {
                    var extension = Path.GetExtension(dto.Photo.FileName).ToLowerInvariant();

                    if (!AllowedExtensions.Contains(extension))
                        return BadRequest("Only JPG, JPEG and PNG files are allowed.");

                    if (dto.Photo.Length > MaxFileSize)
                        return BadRequest("Photo size cannot exceed 5 MB.");

                    var root = _environment.WebRootPath;

                    if (string.IsNullOrWhiteSpace(root))
                        root = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot");

                    var folder = Path.Combine(root, "uploads", "inspections");

                    if (!Directory.Exists(folder))
                        Directory.CreateDirectory(folder);

                    if (!string.IsNullOrWhiteSpace(inspection.PhotoPath))
                    {
                        var oldFile = Path.Combine(root,
                            inspection.PhotoPath.TrimStart('/').Replace('/', Path.DirectorySeparatorChar));

                        if (System.IO.File.Exists(oldFile))
                            System.IO.File.Delete(oldFile);
                    }

                    var fileName = $"{Guid.NewGuid()}{extension}";
                    var filePath = Path.Combine(folder, fileName);

                    using (var stream = new FileStream(filePath, FileMode.Create))
                    {
                        await dto.Photo.CopyToAsync(stream);
                    }

                    inspection.PhotoPath = "/uploads/inspections/" + fileName;
                }

                inspection.UpdatedAt = DateTime.UtcNow;

                await _context.SaveChangesAsync();

                return Ok(inspection);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Message = "An error occurred while updating inspection.",
                    Error = ex.Message
                });
            }
        }

        // DELETE: api/Inspections/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteInspection(int id)
        {
            try
            {
                var inspection = await _context.Inspections
                    .FirstOrDefaultAsync(x => x.InspectionId == id);

                if (inspection == null)
                    return NotFound("Inspection not found.");

                if (!string.IsNullOrWhiteSpace(inspection.PhotoPath))
                {
                    var root = _environment.WebRootPath;

                    if (string.IsNullOrWhiteSpace(root))
                        root = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot");

                    var file = Path.Combine(root,
                        inspection.PhotoPath.TrimStart('/').Replace('/', Path.DirectorySeparatorChar));

                    if (System.IO.File.Exists(file))
                        System.IO.File.Delete(file);
                }

                _context.Inspections.Remove(inspection);
                await _context.SaveChangesAsync();

                return Ok("Inspection deleted successfully.");
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Message = "An error occurred while deleting inspection.",
                    Error = ex.Message
                });
            }
        }
    }
}