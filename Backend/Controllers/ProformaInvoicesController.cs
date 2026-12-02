using IMSBackend.Contracts;
using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.Models;
using IMSBackend.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Text.RegularExpressions;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProformaInvoicesController : ControllerBase
    {
        private static readonly SemaphoreSlim SchemaInitLock = new(1, 1);
        private static volatile bool _schemaEnsured;

        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly PdfService _pdfService;
        private readonly ILogger<ProformaInvoicesController> _logger;

        public ProformaInvoicesController(
            AppDbContext context,
            AuditLogService auditLogService,
            PdfService pdfService,
            ILogger<ProformaInvoicesController> logger)
        {
            _context = context;
            _auditLogService = auditLogService;
            _pdfService = pdfService;
            _logger = logger;
        }

        [HttpGet]
        public async Task<IActionResult> GetProformaInvoices(
            int page = 1,
            int pageSize = 500,
            string? search = null,
            string? status = null,
            string sortBy = "proformaDate",
            string sortOrder = "desc",
            CancellationToken cancellationToken = default)
        {
            try
            {
                await EnsureProformaTablesAsync(cancellationToken);

                page = Math.Max(page, 1);
                pageSize = Math.Clamp(pageSize, 1, 500);

                var query =
                    from proforma in _context.ProformaInvoices.AsNoTracking()
                    join customer in _context.Customers.AsNoTracking()
                        on proforma.CustomerId equals customer.CustomerId into customerGroup
                    from customer in customerGroup.DefaultIfEmpty()
                    join warehouse in _context.Warehouses.AsNoTracking()
                        on proforma.WarehouseId equals warehouse.WarehouseId into warehouseGroup
                    from warehouse in warehouseGroup.DefaultIfEmpty()
                    join convertedInvoice in _context.Invoices.AsNoTracking()
                        on proforma.ConvertedInvoiceId equals convertedInvoice.InvoiceId into convertedGroup
                    from convertedInvoice in convertedGroup.DefaultIfEmpty()
                    where !proforma.IsDeleted
                    select new
                    {
                        Id = proforma.ProformaId,
                        proforma.ProformaId,
                        proforma.ProformaUuid,
                        proforma.InvoiceType,
                        proforma.CustomerId,
                        proforma.WarehouseId,
                        CustomerName = !string.IsNullOrEmpty(proforma.CustomerName)
                            ? proforma.CustomerName
                            : (customer != null ? customer.Name : "No customer"),
                        CustomerMobile = !string.IsNullOrEmpty(proforma.CustomerMobile)
                            ? proforma.CustomerMobile
                            : (customer != null ? customer.Phone : null),
                        CustomerEmail = !string.IsNullOrEmpty(proforma.CustomerEmail)
                            ? proforma.CustomerEmail
                            : (customer != null ? customer.Email : null),
                        proforma.BillingAddress,
                        WarehouseName = warehouse != null ? warehouse.Name : "All Warehouses",
                        proforma.ProformaDate,
                        InvoiceDate = proforma.ProformaDate,
                        proforma.Status,
                        proforma.Subtotal,
                        proforma.DiscountTotal,
                        proforma.TaxTotal,
                        proforma.TotalAmount,
                        proforma.Notes,
                        proforma.ConvertedInvoiceId,
                        ConvertedInvoiceNumber = convertedInvoice != null ? convertedInvoice.InvoiceNumber : null,
                        proforma.ConvertedAt,
                        proforma.CreatedAt,
                        proforma.UpdatedAt,
                        ItemCount = _context.ProformaInvoiceItems.Count(item => item.ProformaId == proforma.ProformaId)
                    };

                if (!string.IsNullOrWhiteSpace(status) && !string.Equals(status.Trim(), "all", StringComparison.OrdinalIgnoreCase))
                {
                    var normalizedStatus = status.Trim().ToLowerInvariant();
                    query = query.Where(item => (item.Status ?? string.Empty).ToLower() == normalizedStatus);
                }

                if (!string.IsNullOrWhiteSpace(search))
                {
                    var normalizedSearch = search.Trim().ToLowerInvariant();
                    query = query.Where(item =>
                        item.CustomerName.ToLower().Contains(normalizedSearch) ||
                        (item.CustomerMobile ?? string.Empty).ToLower().Contains(normalizedSearch) ||
                        (item.Status ?? string.Empty).ToLower().Contains(normalizedSearch));
                }

                var totalRecords = await query.CountAsync(cancellationToken);

                query = (sortBy.Trim().ToLowerInvariant(), sortOrder.Trim().ToLowerInvariant()) switch
                {
                    ("customer", "asc") => query.OrderBy(x => x.CustomerName),
                    ("customer", "desc") => query.OrderByDescending(x => x.CustomerName),
                    ("amount", "asc") => query.OrderBy(x => x.TotalAmount),
                    ("amount", "desc") => query.OrderByDescending(x => x.TotalAmount),
                    ("status", "asc") => query.OrderBy(x => x.Status),
                    ("status", "desc") => query.OrderByDescending(x => x.Status),
                    ("date", "asc") or ("proformadate", "asc") => query.OrderBy(x => x.ProformaDate).ThenBy(x => x.ProformaId),
                    _ => query.OrderByDescending(x => x.ProformaDate).ThenByDescending(x => x.ProformaId)
                };

                var items = await query
                    .Skip((page - 1) * pageSize)
                    .Take(pageSize)
                    .ToListAsync(cancellationToken);

                return Ok(ApiResponse<object>.Ok(
                    new
                    {
                        page,
                        pageSize,
                        totalRecords,
                        totalPages = (int)Math.Ceiling((double)totalRecords / pageSize),
                        data = items
                    },
                    traceId: HttpContext.TraceIdentifier));
            }
            catch (Exception exception)
            {
                _logger.LogError(exception, "Failed to load proforma invoices. TraceId: {TraceId}", HttpContext.TraceIdentifier);
                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetInnermostMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetProformaInvoice(int id, CancellationToken cancellationToken)
        {
            var proforma = await FindProformaWithDetailsAsync(id, cancellationToken);
            if (proforma == null || proforma.IsDeleted)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Proforma invoice not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            return Ok(ApiResponse<object>.Ok(
                ToProformaResponse(proforma),
                traceId: HttpContext.TraceIdentifier));
        }

        [HttpPost]
        public async Task<IActionResult> CreateProformaInvoice(
            [FromBody] ProformaInvoiceDto dto,
            CancellationToken cancellationToken)
        {
            try
            {
                await EnsureProformaTablesAsync(cancellationToken);

                var validationResult = await ValidateAndBuildDraftAsync(dto, cancellationToken);
                if (validationResult.ErrorResult != null)
                {
                    return validationResult.ErrorResult;
                }

                var draft = validationResult.Draft!;
                var now = DateTime.UtcNow;

                var proforma = new ProformaInvoice
                {
                    ProformaUuid = Guid.NewGuid().ToString("D"),
                    InvoiceType = "PROFORMA",
                    CustomerId = draft.CustomerId,
                    WarehouseId = draft.WarehouseId,

                    BusinessName = draft.BusinessName,
                    BusinessOwnerName = draft.BusinessOwnerName,
                    BusinessMobile = draft.BusinessMobile,
                    BusinessEmail = draft.BusinessEmail,
                    BusinessAddress = draft.BusinessAddress,
                    BusinessGstNumber = draft.BusinessGstNumber,

                    CustomerName = draft.CustomerName,
                    CustomerMobile = draft.CustomerMobile,
                    CustomerEmail = draft.CustomerEmail,
                    BillingAddress = draft.BillingAddress,

                    ProformaDate = draft.ProformaDate,
                    Status = "Active",
                    Subtotal = draft.Subtotal,
                    DiscountTotal = draft.DiscountTotal,
                    TaxTotal = draft.TaxTotal,
                    TotalAmount = draft.TotalAmount,
                    Notes = draft.Notes,
                    CreatedBy = ResolveCurrentUserId(),
                    IsDeleted = false,
                    CreatedAt = now,
                    UpdatedAt = now,
                    Items = draft.Items.Select(line => new ProformaInvoiceItem
                    {
                        ProductId = line.ProductId,
                        VariantId = line.VariantId,
                        Quantity = line.Quantity,
                        Price = line.Price,
                        DiscountPercent = line.DiscountPercent,
                        DiscountAmount = line.DiscountAmount,
                        TaxPercent = line.TaxPercent,
                        TaxAmount = line.TaxAmount,
                        Total = line.LineTotal,
                        Unit = line.Unit,
                        Hsn = line.Hsn
                    }).ToList()
                };

                _context.ProformaInvoices.Add(proforma);
                await _context.SaveChangesAsync(cancellationToken);

                await _auditLogService.LogAsync(
                    "CREATE_PROFORMA_INVOICE",
                    "Sales",
                    proforma.ProformaId,
                    $"Proforma invoice created for {proforma.CustomerName}",
                    "proforma_invoices",
                    cancellationToken);

                var created = await FindProformaWithDetailsAsync(proforma.ProformaId, cancellationToken);

                return CreatedAtAction(
                    nameof(GetProformaInvoice),
                    new { id = proforma.ProformaId },
                    ApiResponse<object>.Ok(
                        created != null ? ToProformaResponse(created) : new { proforma.ProformaId, proforma.ProformaUuid },
                        "Proforma invoice saved successfully.",
                        HttpContext.TraceIdentifier));
            }
            catch (DbUpdateException exception)
            {
                _logger.LogError(
                    exception,
                    "Proforma invoice create failed. InnerException: {InnerException}. TraceId: {TraceId}",
                    exception.InnerException?.ToString() ?? "No inner exception",
                    HttpContext.TraceIdentifier);

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetDbUpdateUserMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
            catch (Exception exception)
            {
                _logger.LogError(
                    exception,
                    "Proforma invoice create failed. InnerException: {InnerException}. TraceId: {TraceId}",
                    exception.InnerException?.ToString() ?? "No inner exception",
                    HttpContext.TraceIdentifier);

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetInnermostMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
        }

        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateProformaInvoice(
            int id,
            [FromBody] ProformaInvoiceDto dto,
            CancellationToken cancellationToken)
        {
            try
            {
                await EnsureProformaTablesAsync(cancellationToken);

                var proforma = await _context.ProformaInvoices
                    .Include(p => p.Items)
                    .FirstOrDefaultAsync(p => p.ProformaId == id && !p.IsDeleted, cancellationToken);

                if (proforma == null)
                {
                    return NotFound(ApiResponse<object>.Fail(
                        "Proforma invoice not found.",
                        traceId: HttpContext.TraceIdentifier));
                }

                if (string.Equals(proforma.Status, "Converted", StringComparison.OrdinalIgnoreCase) ||
                    proforma.ConvertedInvoiceId.HasValue)
                {
                    return Conflict(ApiResponse<object>.Fail(
                        "Converted proforma invoices cannot be edited.",
                        traceId: HttpContext.TraceIdentifier));
                }

                var validationResult = await ValidateAndBuildDraftAsync(dto, cancellationToken);
                if (validationResult.ErrorResult != null)
                {
                    return validationResult.ErrorResult;
                }

                var draft = validationResult.Draft!;
                var now = DateTime.UtcNow;

                proforma.CustomerId = draft.CustomerId;
                proforma.WarehouseId = draft.WarehouseId;
                proforma.BusinessName = draft.BusinessName;
                proforma.BusinessOwnerName = draft.BusinessOwnerName;
                proforma.BusinessMobile = draft.BusinessMobile;
                proforma.BusinessEmail = draft.BusinessEmail;
                proforma.BusinessAddress = draft.BusinessAddress;
                proforma.BusinessGstNumber = draft.BusinessGstNumber;
                proforma.CustomerName = draft.CustomerName;
                proforma.CustomerMobile = draft.CustomerMobile;
                proforma.CustomerEmail = draft.CustomerEmail;
                proforma.BillingAddress = draft.BillingAddress;
                proforma.ProformaDate = draft.ProformaDate;
                proforma.Subtotal = draft.Subtotal;
                proforma.DiscountTotal = draft.DiscountTotal;
                proforma.TaxTotal = draft.TaxTotal;
                proforma.TotalAmount = draft.TotalAmount;
                proforma.Notes = draft.Notes;
                proforma.UpdatedAt = now;

                if (proforma.Items != null && proforma.Items.Count > 0)
                {
                    _context.ProformaInvoiceItems.RemoveRange(proforma.Items);
                }

                proforma.Items = draft.Items.Select(line => new ProformaInvoiceItem
                {
                    ProformaId = proforma.ProformaId,
                    ProductId = line.ProductId,
                    VariantId = line.VariantId,
                    Quantity = line.Quantity,
                    Price = line.Price,
                    DiscountPercent = line.DiscountPercent,
                    DiscountAmount = line.DiscountAmount,
                    TaxPercent = line.TaxPercent,
                    TaxAmount = line.TaxAmount,
                    Total = line.LineTotal,
                    Unit = line.Unit,
                    Hsn = line.Hsn
                }).ToList();

                await _context.SaveChangesAsync(cancellationToken);

                await _auditLogService.LogAsync(
                    "UPDATE_PROFORMA_INVOICE",
                    "Sales",
                    proforma.ProformaId,
                    $"Proforma invoice updated for {proforma.CustomerName}",
                    "proforma_invoices",
                    cancellationToken);

                var updated = await FindProformaWithDetailsAsync(proforma.ProformaId, cancellationToken);

                return Ok(ApiResponse<object>.Ok(
                    updated != null ? ToProformaResponse(updated) : new { proforma.ProformaId, proforma.ProformaUuid },
                    "Proforma invoice updated successfully.",
                    HttpContext.TraceIdentifier));
            }
            catch (DbUpdateException exception)
            {
                _logger.LogError(
                    exception,
                    "Proforma invoice update failed. InnerException: {InnerException}. TraceId: {TraceId}",
                    exception.InnerException?.ToString() ?? "No inner exception",
                    HttpContext.TraceIdentifier);

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetDbUpdateUserMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
            catch (Exception exception)
            {
                _logger.LogError(
                    exception,
                    "Proforma invoice update failed. InnerException: {InnerException}. TraceId: {TraceId}",
                    exception.InnerException?.ToString() ?? "No inner exception",
                    HttpContext.TraceIdentifier);

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetInnermostMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
        }

        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteProformaInvoice(int id, CancellationToken cancellationToken)
        {
            try
            {
                await EnsureProformaTablesAsync(cancellationToken);

                var proforma = await _context.ProformaInvoices
                    .FirstOrDefaultAsync(p => p.ProformaId == id && !p.IsDeleted, cancellationToken);

                if (proforma == null)
                {
                    return NotFound(ApiResponse<object>.Fail(
                        "Proforma invoice not found.",
                        traceId: HttpContext.TraceIdentifier));
                }

                if (string.Equals(proforma.Status, "Converted", StringComparison.OrdinalIgnoreCase) ||
                    proforma.ConvertedInvoiceId.HasValue)
                {
                    return Conflict(ApiResponse<object>.Fail(
                        "Converted proforma invoices cannot be deleted because they are linked to an official Sales Invoice.",
                        traceId: HttpContext.TraceIdentifier));
                }

                proforma.IsDeleted = true;
                proforma.UpdatedAt = DateTime.UtcNow;

                await _context.SaveChangesAsync(cancellationToken);

                await _auditLogService.LogAsync(
                    "DELETE_PROFORMA_INVOICE",
                    "Sales",
                    proforma.ProformaId,
                    $"Proforma invoice deleted for {proforma.CustomerName}",
                    "proforma_invoices",
                    cancellationToken);

                return Ok(ApiResponse<object>.Ok(
                    new { proformaId = id },
                    "Proforma invoice deleted successfully.",
                    HttpContext.TraceIdentifier));
            }
            catch (Exception exception)
            {
                _logger.LogError(
                    exception,
                    "Proforma invoice delete failed. InnerException: {InnerException}. TraceId: {TraceId}",
                    exception.InnerException?.ToString() ?? "No inner exception",
                    HttpContext.TraceIdentifier);

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetInnermostMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
        }

        [HttpGet("{id:int}/pdf")]
        public async Task<IActionResult> DownloadProformaPdf(int id, CancellationToken cancellationToken)
        {
            var proforma = await FindProformaWithDetailsAsync(id, cancellationToken);
            if (proforma == null || proforma.IsDeleted)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Proforma invoice not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var pdfBytes = _pdfService.GenerateProformaPdf(proforma);

            return File(
                pdfBytes,
                "application/pdf",
                $"Proforma-Invoice-{proforma.ProformaDate:yyyyMMdd}.pdf");
        }

        private async Task<(IActionResult? ErrorResult, ValidatedProformaDraft? Draft)> ValidateAndBuildDraftAsync(
            ProformaInvoiceDto? dto,
            CancellationToken cancellationToken)
        {
            if (dto == null)
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "Proforma invoice payload is required.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            var requestedType = string.IsNullOrWhiteSpace(dto.InvoiceType)
                ? "PROFORMA"
                : dto.InvoiceType.Trim().ToUpperInvariant();

            if (requestedType != "PROFORMA")
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "Invalid invoice type for proforma endpoint. Expected PROFORMA.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            Customer? selectedCustomer = null;
            if (dto.CustomerId.GetValueOrDefault() > 0)
            {
                selectedCustomer = await _context.Customers
                    .AsNoTracking()
                    .FirstOrDefaultAsync(c => c.CustomerId == dto.CustomerId!.Value, cancellationToken);
            }

            var rawMobile = dto.CustomerMobile?.Trim() ?? selectedCustomer?.Phone?.Trim() ?? string.Empty;
            var mobileDigits = Regex.Replace(rawMobile, @"\D", "");
            var customerName = !string.IsNullOrWhiteSpace(dto.CustomerName)
                ? dto.CustomerName.Trim()
                : (selectedCustomer?.Name ?? string.Empty);

            if (string.IsNullOrWhiteSpace(customerName))
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "Customer Name is required.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            if (string.IsNullOrWhiteSpace(rawMobile) || mobileDigits.Length < 10)
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "A valid Customer Mobile Number (minimum 10 digits) is required.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            if (dto.Items == null || dto.Items.Count == 0)
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "At least one proforma item is required.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            var lines = dto.Items.Select(item =>
            {
                var gross = item.Quantity * item.Price;
                var discPercent = Math.Clamp(item.DiscountPercent, 0m, 100m);
                var discAmount = item.DiscountAmount > 0
                    ? item.DiscountAmount
                    : (discPercent > 0 ? Math.Round(gross * (discPercent / 100m), 2) : 0m);
                discAmount = Math.Clamp(discAmount, 0m, gross);
                var taxable = Math.Max(0m, gross - discAmount);
                var taxPercent = Math.Max(0m, item.TaxPercent);
                var taxAmount = item.TaxAmount > 0
                    ? item.TaxAmount
                    : (taxPercent > 0 ? Math.Round(taxable * (taxPercent / 100m), 2) : 0m);
                var lineTotal = taxable + taxAmount;

                return new ProformaLineDraft(
                    item.ProductId,
                    item.VariantId,
                    item.Quantity,
                    item.Price,
                    discPercent,
                    discAmount,
                    taxPercent,
                    taxAmount,
                    lineTotal,
                    Truncate(item.Unit, 64),
                    Truncate(item.Hsn, 64));
            }).ToList();

            var invalidLine = lines.FirstOrDefault(line =>
                line.ProductId <= 0 ||
                line.Quantity <= 0 ||
                line.Price < 0 ||
                line.DiscountPercent < 0 ||
                line.DiscountPercent > 100 ||
                line.TaxPercent < 0);

            if (invalidLine != null)
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "Each proforma item must include a valid product, quantity greater than zero, non-negative unit price, valid discount (0-100%), and non-negative tax.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            var subtotal = lines.Sum(l => l.Quantity * l.Price);
            var discountTotal = lines.Sum(l => l.DiscountAmount);
            var taxTotal = lines.Sum(l => l.TaxAmount);
            var totalAmount = lines.Sum(l => l.LineTotal);

            if (totalAmount <= 0)
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "Proforma invoice total must be greater than zero.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            var selectedWarehouseId = dto.WarehouseId.GetValueOrDefault();
            if (selectedWarehouseId < 0)
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    "Invalid warehouse selection.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            if (selectedWarehouseId > 0)
            {
                var warehouseExists = await _context.Warehouses
                    .AsNoTracking()
                    .AnyAsync(w => w.WarehouseId == selectedWarehouseId, cancellationToken);

                if (!warehouseExists)
                {
                    return (BadRequest(ApiResponse<object>.Fail(
                        "Selected warehouse was not found.",
                        traceId: HttpContext.TraceIdentifier)), null);
                }
            }

            var productIds = lines.Select(l => l.ProductId).Distinct().ToList();
            var validProductIds = await _context.Products
                .AsNoTracking()
                .Where(p => productIds.Contains(p.ProductId) && !p.IsDeleted)
                .Select(p => p.ProductId)
                .ToListAsync(cancellationToken);

            var missingProductId = productIds.FirstOrDefault(id => !validProductIds.Contains(id));
            if (missingProductId > 0)
            {
                return (BadRequest(ApiResponse<object>.Fail(
                    $"Selected product {missingProductId} was not found.",
                    traceId: HttpContext.TraceIdentifier)), null);
            }

            var systemSettings = await _context.SystemSettings
                .AsNoTracking()
                .FirstOrDefaultAsync(cancellationToken);

            var proformaDate = dto.ProformaDate ?? dto.InvoiceDate ?? DateTime.UtcNow;
            var customerEmail = !string.IsNullOrWhiteSpace(dto.CustomerEmail)
                ? dto.CustomerEmail.Trim()
                : selectedCustomer?.Email?.Trim();

            var draft = new ValidatedProformaDraft(
                selectedCustomer?.CustomerId,
                selectedWarehouseId > 0 ? selectedWarehouseId : null,
                Truncate(!string.IsNullOrWhiteSpace(dto.BusinessName) ? dto.BusinessName : (systemSettings?.CompanyName ?? "IMS Business"), 255) ?? "IMS Business",
                Truncate(!string.IsNullOrWhiteSpace(dto.BusinessOwnerName) ? dto.BusinessOwnerName : (systemSettings?.BusinessOwnerName ?? ""), 255) ?? "",
                Truncate(!string.IsNullOrWhiteSpace(dto.BusinessMobile) ? dto.BusinessMobile : (systemSettings?.CompanyPhone ?? ""), 50) ?? "",
                Truncate(!string.IsNullOrWhiteSpace(dto.BusinessEmail) ? dto.BusinessEmail : (systemSettings?.CompanyEmail ?? ""), 255) ?? "",
                !string.IsNullOrWhiteSpace(dto.BusinessAddress) ? dto.BusinessAddress.Trim() : (systemSettings?.CompanyAddress ?? ""),
                Truncate(!string.IsNullOrWhiteSpace(dto.BusinessGstNumber) ? dto.BusinessGstNumber : (systemSettings?.GstNumber ?? ""), 100) ?? "",
                Truncate(customerName, 255) ?? customerName,
                Truncate(rawMobile, 50) ?? rawMobile,
                Truncate(customerEmail, 255),
                string.IsNullOrWhiteSpace(dto.BillingAddress) ? null : dto.BillingAddress.Trim(),
                proformaDate,
                subtotal,
                discountTotal,
                taxTotal,
                totalAmount,
                string.IsNullOrWhiteSpace(dto.Notes) ? null : dto.Notes.Trim(),
                lines);

            return (null, draft);
        }

        private async Task<ProformaInvoice?> FindProformaWithDetailsAsync(int id, CancellationToken cancellationToken)
        {
            return await _context.ProformaInvoices
                .AsNoTracking()
                .Include(p => p.Customer)
                .Include(p => p.Warehouse)
                .Include(p => p.ConvertedInvoice)
                .Include(p => p.Items!)
                    .ThenInclude(i => i.Product)
                .FirstOrDefaultAsync(p => p.ProformaId == id, cancellationToken);
        }

        private static object ToProformaResponse(ProformaInvoice proforma)
        {
            var items = proforma.Items?
                .Select(item => new
                {
                    item.Id,
                    item.ProformaId,
                    item.ProductId,
                    ProductName = item.Product?.Name ?? "Unknown product",
                    ProductSku = item.Product?.SKU,
                    ProductImageUrl = item.Product?.ImageUrl,
                    item.VariantId,
                    item.Quantity,
                    item.Price,
                    UnitPrice = item.Price,
                    item.DiscountPercent,
                    item.DiscountAmount,
                    item.TaxPercent,
                    item.TaxAmount,
                    item.Total,
                    Unit = !string.IsNullOrWhiteSpace(item.Unit) ? item.Unit : "Nos",
                    item.Hsn
                })
                .Cast<object>()
                .ToList() ?? new List<object>();

            return new
            {
                Id = proforma.ProformaId,
                proforma.ProformaId,
                proforma.ProformaUuid,
                InvoiceType = proforma.InvoiceType ?? "PROFORMA",
                proforma.CustomerId,
                proforma.WarehouseId,
                WarehouseName = proforma.Warehouse?.Name ?? "All Warehouses",

                CustomerName = !string.IsNullOrEmpty(proforma.CustomerName)
                    ? proforma.CustomerName
                    : (proforma.Customer?.Name ?? "No customer"),
                CustomerMobile = !string.IsNullOrEmpty(proforma.CustomerMobile)
                    ? proforma.CustomerMobile
                    : proforma.Customer?.Phone,
                CustomerPhone = !string.IsNullOrEmpty(proforma.CustomerMobile)
                    ? proforma.CustomerMobile
                    : proforma.Customer?.Phone,
                CustomerEmail = !string.IsNullOrEmpty(proforma.CustomerEmail)
                    ? proforma.CustomerEmail
                    : proforma.Customer?.Email,
                proforma.BillingAddress,

                proforma.BusinessName,
                proforma.BusinessOwnerName,
                proforma.BusinessMobile,
                proforma.BusinessEmail,
                proforma.BusinessAddress,
                proforma.BusinessGstNumber,

                proforma.ProformaDate,
                InvoiceDate = proforma.ProformaDate,
                proforma.Status,
                proforma.Subtotal,
                proforma.DiscountTotal,
                proforma.TaxTotal,
                proforma.TotalAmount,
                proforma.Notes,
                proforma.ConvertedInvoiceId,
                ConvertedInvoiceNumber = proforma.ConvertedInvoice?.InvoiceNumber,
                proforma.ConvertedAt,
                proforma.CreatedAt,
                proforma.UpdatedAt,
                ItemCount = items.Count,
                Items = items
            };
        }

        private async Task EnsureProformaTablesAsync(CancellationToken cancellationToken)
        {
            if (_schemaEnsured)
            {
                return;
            }

            await SchemaInitLock.WaitAsync(cancellationToken);
            try
            {
                if (_schemaEnsured)
                {
                    return;
                }

                await _context.Database.ExecuteSqlRawAsync(@"
                    CREATE TABLE IF NOT EXISTS `proforma_invoices` (
                        `proforma_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
                        `proforma_uuid` CHAR(36) NOT NULL,
                        `invoice_type` VARCHAR(20) NOT NULL DEFAULT 'PROFORMA',
                        `customer_id` INT NULL,
                        `warehouse_id` INT NULL,
                        `business_name` VARCHAR(255) NULL,
                        `business_owner_name` VARCHAR(255) NULL,
                        `business_mobile` VARCHAR(50) NULL,
                        `business_email` VARCHAR(255) NULL,
                        `business_address` TEXT NULL,
                        `business_gst_number` VARCHAR(100) NULL,
                        `customer_name` VARCHAR(255) NULL,
                        `customer_mobile` VARCHAR(50) NULL,
                        `customer_email` VARCHAR(255) NULL,
                        `billing_address` TEXT NULL,
                        `proforma_date` DATETIME NOT NULL,
                        `status` VARCHAR(32) NOT NULL DEFAULT 'Active',
                        `subtotal` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `discount_total` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `tax_total` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `total_amount` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `notes` TEXT NULL,
                        `converted_invoice_id` INT NULL,
                        `converted_at` DATETIME NULL,
                        `created_by` INT NULL,
                        `is_deleted` TINYINT(1) NOT NULL DEFAULT 0,
                        `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                        UNIQUE KEY `uq_proforma_uuid` (`proforma_uuid`),
                        INDEX `idx_proforma_customer_id` (`customer_id`),
                        INDEX `idx_proforma_warehouse_id` (`warehouse_id`),
                        INDEX `idx_proforma_status_deleted` (`status`, `is_deleted`),
                        INDEX `idx_proforma_converted_invoice` (`converted_invoice_id`)
                    );", cancellationToken);

                await _context.Database.ExecuteSqlRawAsync(@"
                    CREATE TABLE IF NOT EXISTS `proforma_invoice_items` (
                        `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
                        `proforma_id` INT NOT NULL,
                        `product_id` INT NOT NULL,
                        `variant_id` INT NULL,
                        `quantity` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `price` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `discount_percent` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `discount_amount` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `tax_percent` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `tax_amount` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `total` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
                        `unit` VARCHAR(64) NULL,
                        `hsn` VARCHAR(64) NULL,
                        INDEX `idx_proforma_items_proforma_id` (`proforma_id`),
                        INDEX `idx_proforma_items_product_id` (`product_id`)
                    );", cancellationToken);

                _schemaEnsured = true;
            }
            finally
            {
                SchemaInitLock.Release();
            }
        }

        private static string? Truncate(string? value, int maxLength)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                return null;
            }

            var trimmed = value.Trim();
            return trimmed.Length <= maxLength ? trimmed : trimmed[..maxLength];
        }

        private static string GetDbUpdateUserMessage(DbUpdateException exception)
        {
            var detail = GetInnermostMessage(exception);

            if (detail.Contains("foreign key", StringComparison.OrdinalIgnoreCase) ||
                detail.Contains("constraint", StringComparison.OrdinalIgnoreCase))
            {
                return $"Proforma invoice could not be saved because a selected customer, warehouse, or product is invalid. {detail}";
            }

            if (detail.Contains("duplicate", StringComparison.OrdinalIgnoreCase) ||
                detail.Contains("unique", StringComparison.OrdinalIgnoreCase))
            {
                return $"Proforma invoice could not be saved because duplicate data exists. {detail}";
            }

            return detail;
        }

        private static string GetInnermostMessage(Exception exception)
        {
            var current = exception;
            while (current.InnerException != null)
            {
                current = current.InnerException;
            }

            return string.IsNullOrWhiteSpace(current.Message)
                ? exception.Message
                : current.Message;
        }

        private int? ResolveCurrentUserId()
        {
            var userIdClaim = User?.FindFirst("UserId")?.Value;
            return int.TryParse(userIdClaim, out var userId) ? userId : null;
        }

        private sealed record ProformaLineDraft(
            int ProductId,
            int? VariantId,
            decimal Quantity,
            decimal Price,
            decimal DiscountPercent,
            decimal DiscountAmount,
            decimal TaxPercent,
            decimal TaxAmount,
            decimal LineTotal,
            string? Unit,
            string? Hsn);

        private sealed record ValidatedProformaDraft(
            int? CustomerId,
            int? WarehouseId,
            string BusinessName,
            string BusinessOwnerName,
            string BusinessMobile,
            string BusinessEmail,
            string BusinessAddress,
            string BusinessGstNumber,
            string CustomerName,
            string CustomerMobile,
            string? CustomerEmail,
            string? BillingAddress,
            DateTime ProformaDate,
            decimal Subtotal,
            decimal DiscountTotal,
            decimal TaxTotal,
            decimal TotalAmount,
            string? Notes,
            List<ProformaLineDraft> Items);
    }
}
