using IMSBackend.Data;
using IMSBackend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using IMSBackend.DTOs;

namespace IMSBackend.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class SystemSettingsController : ControllerBase
    {
        private readonly AppDbContext _context;

        public SystemSettingsController(AppDbContext context)
        {
            _context = context;
        }

        // =====================================
        // GET SETTINGS
        // =====================================
        [HttpGet]
        public async Task<IActionResult> GetSettings()
        {
            var settings = await _context.SystemSettings
                .AsNoTracking()
                .FirstOrDefaultAsync();

            if (settings == null)
            {
                return Ok(new SystemSettingsDto
                {
                    Currency = "INR",
                    Timezone = "Asia/Kolkata",
                    InvoicePrefix = "INV",
                    InvoiceStartNumber = 1,
                    DefaultReorderLevel = 10,
                    StockValuationMethod = "FIFO",
                    DefaultUnitType = "pcs",
                    EnableBarcode = true,
                    AutoStockUpdate = true,
                    LowStockAlert = true,
                    EmailNotifications = true,
                    ThemeMode = "light",
                    Language = "english"
                });
            }

            var dto = new SystemSettingsDto
            {
                CompanyName = settings.CompanyName,
                BusinessOwnerName = settings.BusinessOwnerName,
                CompanyEmail = settings.CompanyEmail,
                CompanyPhone = settings.CompanyPhone,
                CompanyAddress = settings.CompanyAddress,

                CompanyLogo = settings.CompanyLogo,

                GstNumber = settings.GstNumber,
                Currency = settings.Currency,
                Timezone = settings.Timezone,

                AllowNegativeStock = settings.AllowNegativeStock,
                DefaultReorderLevel = settings.DefaultReorderLevel,
                StockValuationMethod = settings.StockValuationMethod,

                InvoicePrefix = settings.InvoicePrefix,
                InvoiceStartNumber = settings.InvoiceStartNumber,

                EnableAuditLogs = settings.EnableAuditLogs,
                AuditRetentionDays = settings.AuditRetentionDays,

                LowStockAlert = settings.LowStockAlert,

                DefaultUnitType = settings.DefaultUnitType,
                EnableBarcode = settings.EnableBarcode,
                AutoStockUpdate = settings.AutoStockUpdate,
                EmailNotifications = settings.EmailNotifications,
                LowStockNotifications = settings.LowStockNotifications,
                PurchaseNotifications = settings.PurchaseNotifications,
                SalesNotifications = settings.SalesNotifications,
                SystemAlerts = settings.SystemAlerts,

                EnableTwoFactorAuth = settings.EnableTwoFactorAuth,

                ThemeMode = settings.ThemeMode,
                Language = settings.Language,
                CollapseSidebar = settings.CollapseSidebar


            };

            return Ok(dto);
        }

        // =====================================
        // UPDATE SETTINGS
        // =====================================
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateSettings(
            int id,
            [FromBody] SystemSettingsDto updated)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            var settings = await _context.SystemSettings
                .FirstOrDefaultAsync(x => x.SettingId == id);

            if (settings == null)
            {
                settings = new SystemSetting
                {
                    CreatedAt = DateTime.UtcNow
                };
                _context.SystemSettings.Add(settings);
            }

            // Company
            settings.CompanyName = updated.CompanyName;
            if (updated.BusinessOwnerName != null)
            {
                settings.BusinessOwnerName = updated.BusinessOwnerName;
            }
            settings.CompanyEmail = updated.CompanyEmail;
            settings.CompanyPhone = updated.CompanyPhone;
            settings.CompanyAddress = updated.CompanyAddress;

            settings.CompanyLogo = updated.CompanyLogo;

            settings.GstNumber = updated.GstNumber;
            settings.Currency = updated.Currency;
            settings.Timezone = updated.Timezone;

            // Sales
            settings.InvoicePrefix = updated.InvoicePrefix;
            settings.InvoiceStartNumber = updated.InvoiceStartNumber;

            // Inventory
            settings.AllowNegativeStock = updated.AllowNegativeStock;
            settings.DefaultReorderLevel = updated.DefaultReorderLevel;
            settings.StockValuationMethod = updated.StockValuationMethod;
            settings.LowStockAlert = updated.LowStockAlert;


            settings.DefaultUnitType = updated.DefaultUnitType;
            settings.EnableBarcode = updated.EnableBarcode;
            settings.AutoStockUpdate = updated.AutoStockUpdate;


            // Notifications
            settings.EmailNotifications = updated.EmailNotifications;
            settings.LowStockNotifications = updated.LowStockNotifications;
            settings.PurchaseNotifications = updated.PurchaseNotifications;
            settings.SalesNotifications = updated.SalesNotifications;
            settings.SystemAlerts = updated.SystemAlerts;

            // Security
            Console.WriteLine($"Received TwoFactor: {updated.EnableTwoFactorAuth}");
            settings.EnableTwoFactorAuth = updated.EnableTwoFactorAuth;

            // Theme
            settings.ThemeMode = updated.ThemeMode;
            settings.Language = updated.Language;
            settings.CollapseSidebar = updated.CollapseSidebar;

            // Audit
            settings.EnableAuditLogs = updated.EnableAuditLogs;
            settings.AuditRetentionDays = updated.AuditRetentionDays;

            // Create Audit Log
            _context.AuditLogs.Add(new AuditLog
            {
                UserId = null,
                Action = "UPDATE",
                Module = "System Settings",
                TableName = "system_settings",
                RecordId = settings.SettingId,
                Description = "System settings updated by administrator",
                CreatedAt = DateTime.UtcNow
            });

            await _context.SaveChangesAsync();

            return Ok(new
            {
                success = true,
                message = "System settings updated successfully",
                data = settings
            });
        }


        [HttpPost("upload-logo/{id}")]
        public async Task<IActionResult> UploadLogo(int id, IFormFile file)
        {
            var settings = await _context.SystemSettings
                .FirstOrDefaultAsync(x => x.SettingId == id);

            if (settings == null)
                return NotFound("Settings not found");

            if (file == null || file.Length == 0)
                return BadRequest("No file uploaded");

            var uploadsFolder = Path.Combine(
                Directory.GetCurrentDirectory(),
                "wwwroot/companylogos");

            if (!Directory.Exists(uploadsFolder))
                Directory.CreateDirectory(uploadsFolder);

            var fileName = Guid.NewGuid() +
                           Path.GetExtension(file.FileName);

            var filePath = Path.Combine(uploadsFolder, fileName);

            using (var stream = new FileStream(filePath, FileMode.Create))
            {
                await file.CopyToAsync(stream);
            }

            settings.CompanyLogo = "/companylogos/" + fileName;

            await _context.SaveChangesAsync();

            return Ok(new
            {
                message = "Company logo uploaded successfully",
                logoUrl = settings.CompanyLogo
            });
        }




        [HttpDelete("remove-logo/{id}")]
        public async Task<IActionResult> RemoveLogo(int id)
        {
            var settings = await _context.SystemSettings
                .FirstOrDefaultAsync(x => x.SettingId == id);

            if (settings == null)
                return NotFound("Settings not found");

            settings.CompanyLogo = null;

            await _context.SaveChangesAsync();

            return Ok(new
            {
                message = "Company logo removed successfully"
            });
        }

        // =====================================
        // GET BUSINESS DETAILS (Settings & Invoice Population)
        // =====================================
        [HttpGet("business-details")]
        public async Task<IActionResult> GetBusinessDetails()
        {
            var settings = await _context.SystemSettings
                .AsNoTracking()
                .FirstOrDefaultAsync();

            var result = new
            {
                businessName = settings?.CompanyName ?? "",
                businessOwnerName = settings?.BusinessOwnerName ?? "",
                businessMobile = settings?.CompanyPhone ?? "",
                businessEmail = settings?.CompanyEmail ?? "",
                businessAddress = settings?.CompanyAddress ?? "",
                gstNumber = settings?.GstNumber ?? ""
            };

            return Ok(new
            {
                success = true,
                data = result
            });
        }

        // =====================================
        // UPDATE BUSINESS DETAILS
        // =====================================
        [HttpPut("business-details")]
        public async Task<IActionResult> UpdateBusinessDetails([FromBody] BusinessDetailsDto dto)
        {
            if (!ModelState.IsValid)
            {
                var errors = ModelState
                    .Where(x => x.Value?.Errors.Count > 0)
                    .ToDictionary(
                        k => k.Key,
                        v => v.Value!.Errors.Select(e => e.ErrorMessage).ToArray()
                    );
                return BadRequest(new
                {
                    success = false,
                    message = "Validation failed.",
                    errors = errors
                });
            }

            // Role restriction check
            var userRole = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value
                ?? User.FindFirst("role")?.Value;

            if (User.Identity?.IsAuthenticated == true &&
                !string.IsNullOrWhiteSpace(userRole) &&
                !string.Equals(userRole, "Admin", StringComparison.OrdinalIgnoreCase))
            {
                return StatusCode(StatusCodes.Status403Forbidden, new
                {
                    success = false,
                    message = "Only authorized admin users can modify business details."
                });
            }

            var settings = await _context.SystemSettings.FirstOrDefaultAsync();
            if (settings == null)
            {
                settings = new SystemSetting
                {
                    CreatedAt = DateTime.UtcNow
                };
                _context.SystemSettings.Add(settings);
            }

            settings.CompanyName = dto.BusinessName?.Trim();
            settings.BusinessOwnerName = dto.BusinessOwnerName?.Trim();
            settings.CompanyPhone = dto.BusinessMobile?.Trim();
            settings.CompanyEmail = dto.BusinessEmail?.Trim();
            settings.CompanyAddress = dto.BusinessAddress?.Trim();
            settings.GstNumber = string.IsNullOrWhiteSpace(dto.GstNumber) ? null : dto.GstNumber.Trim();

            _context.AuditLogs.Add(new AuditLog
            {
                UserId = null,
                Action = "UPDATE",
                Module = "Business Details",
                TableName = "system_settings",
                RecordId = settings.SettingId,
                Description = "Business details updated by administrator",
                CreatedAt = DateTime.UtcNow
            });

            await _context.SaveChangesAsync();

            return Ok(new
            {
                success = true,
                message = "Business details updated successfully.",
                data = new
                {
                    businessName = settings.CompanyName,
                    businessOwnerName = settings.BusinessOwnerName,
                    businessMobile = settings.CompanyPhone,
                    businessEmail = settings.CompanyEmail,
                    businessAddress = settings.CompanyAddress,
                    gstNumber = settings.GstNumber
                }
            });
        }

        // =====================================
        // GET COMPANY PROFILE (For Invoice views & PDF)
        // =====================================
        [HttpGet("company-profile")]
        public async Task<IActionResult> GetCompanyProfile()
        {
            var settings = await _context.SystemSettings
                .AsNoTracking()
                .FirstOrDefaultAsync();

            return Ok(new
            {
                success = true,
                data = new
                {
                    companyName = settings?.CompanyName ?? "IMS Business",
                    businessName = settings?.CompanyName ?? "IMS Business",
                    businessOwnerName = settings?.BusinessOwnerName ?? "",
                    ownerName = settings?.BusinessOwnerName ?? "",
                    companyPhone = settings?.CompanyPhone ?? "",
                    businessMobile = settings?.CompanyPhone ?? "",
                    companyEmail = settings?.CompanyEmail ?? "",
                    businessEmail = settings?.CompanyEmail ?? "",
                    companyAddress = settings?.CompanyAddress ?? "",
                    businessAddress = settings?.CompanyAddress ?? "",
                    companyLogo = settings?.CompanyLogo,
                    gstNumber = settings?.GstNumber ?? "",
                    companyGstin = settings?.GstNumber ?? ""
                }
            });
        }
    }
}