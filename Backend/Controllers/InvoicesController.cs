using IMSBackend.Contracts;
using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.Models;
using IMSBackend.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using System.Data;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class InvoicesController : ControllerBase
    {
        private const string InvoiceSaleMovementType = "sale";

        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly PdfService _pdfService;
        private readonly EmailService _emailService;
        private readonly ILogger<InvoicesController> _logger;

        public InvoicesController(
            AppDbContext context,
            AuditLogService auditLogService,
            PdfService pdfService,
            EmailService emailService,
            ILogger<InvoicesController> logger)
        {
            _context = context;
            _auditLogService = auditLogService;
            _pdfService = pdfService;
            _emailService = emailService;
            _logger = logger;
        }

        [HttpGet]
        [Microsoft.AspNetCore.Authorization.AllowAnonymous]
        public async Task<IActionResult> GetInvoices(
            int page = 1,
            int pageSize = 500,
            string? search = null,
            string sortBy = "invoiceId",
            string sortOrder = "desc",
            CancellationToken cancellationToken = default)
        {
            page = Math.Max(page, 1);
            pageSize = Math.Clamp(pageSize, 1, 500);

            var query =
                from invoice in _context.Invoices.AsNoTracking()
                join customer in _context.Customers.AsNoTracking()
                    on invoice.CustomerId equals customer.CustomerId into customerGroup
                from customer in customerGroup.DefaultIfEmpty()
                join warehouse in _context.Warehouses.AsNoTracking()
                    on invoice.WarehouseId equals warehouse.WarehouseId into warehouseGroup
                from warehouse in warehouseGroup.DefaultIfEmpty()
                where !invoice.IsCancelled &&
                      (invoice.InvoiceType == "SALES" || invoice.InvoiceType == null)
                select new
                {
                    Id = invoice.InvoiceId,
                    invoice.InvoiceId,
                    invoice.SoId,
                    invoice.CustomerId,
                    invoice.WarehouseId,
                    InvoiceType = invoice.InvoiceType ?? "SALES",
                    invoice.ProformaInvoiceId,
                    invoice.Notes,
                    CustomerName = !string.IsNullOrEmpty(invoice.CustomerName)
                        ? invoice.CustomerName
                        : (customer != null ? customer.Name : "No customer"),
                    CustomerMobile = !string.IsNullOrEmpty(invoice.CustomerMobile)
                        ? invoice.CustomerMobile
                        : (customer != null ? customer.Phone : null),
                    CustomerEmail = customer != null ? customer.Email : null,
                    WarehouseName = warehouse != null ? warehouse.Name : "All Warehouses",
                    invoice.InvoiceNumber,
                    invoice.InvoiceDate,
                    invoice.DueDate,
                    invoice.Status,
                    invoice.TotalAmount,
                    invoice.PaidAmount,
                    invoice.BalanceAmount,
                    PaymentMethod = _context.CustomerPayments
    .Where(payment =>
        payment.InvoiceId == invoice.InvoiceId &&
        !payment.IsCancelled)
    .OrderBy(payment => payment.PaymentId)
    .Select(payment => payment.PaymentMethod)
    .FirstOrDefault() ?? "N/A",
                    ReturnedAmount = _context.SalesReturns
                        .Where(returnItem =>
                            returnItem.InvoiceId == invoice.InvoiceId &&
                            (returnItem.Status == "Processed" || returnItem.Status == "Refunded"))
                        .Sum(returnItem => (decimal?)returnItem.GrandTotal) ?? 0,
                    ReturnStatus = (_context.SalesReturns
                        .Where(returnItem =>
                            returnItem.InvoiceId == invoice.InvoiceId &&
                            (returnItem.Status == "Processed" || returnItem.Status == "Refunded"))
                        .Sum(returnItem => (decimal?)returnItem.GrandTotal) ?? 0) <= 0
                        ? null
                        : ((_context.SalesReturns
                            .Where(returnItem =>
                                returnItem.InvoiceId == invoice.InvoiceId &&
                                (returnItem.Status == "Processed" || returnItem.Status == "Refunded"))
                            .Sum(returnItem => (decimal?)returnItem.GrandTotal) ?? 0) >= invoice.TotalAmount
                            ? "Fully Returned"
                            : "Partially Returned"),
                    ItemCount = _context.InvoiceItems.Count(item => item.InvoiceId == invoice.InvoiceId)
                };

            if (!string.IsNullOrWhiteSpace(search))
            {
                var normalizedSearch = search.Trim().ToLowerInvariant();

                query = query.Where(invoice =>
                    (invoice.InvoiceNumber ?? string.Empty).ToLower().Contains(normalizedSearch) ||
                    invoice.CustomerName.ToLower().Contains(normalizedSearch) ||
                    (invoice.Status ?? string.Empty).ToLower().Contains(normalizedSearch));
            }

            var totalRecords = await query.CountAsync(cancellationToken);

            query = (sortBy.Trim().ToLowerInvariant(), sortOrder.Trim().ToLowerInvariant()) switch
            {
                ("invoice", "asc") => query.OrderBy(invoice => invoice.InvoiceNumber),
                ("invoice", "desc") => query.OrderByDescending(invoice => invoice.InvoiceNumber),
                ("customer", "asc") => query.OrderBy(invoice => invoice.CustomerName),
                ("customer", "desc") => query.OrderByDescending(invoice => invoice.CustomerName),
                ("amount", "asc") => query.OrderBy(invoice => invoice.TotalAmount),
                ("amount", "desc") => query.OrderByDescending(invoice => invoice.TotalAmount),
                ("date", "asc") => query.OrderBy(invoice => invoice.InvoiceDate).ThenBy(invoice => invoice.InvoiceNumber),
                ("date", "desc") => query.OrderByDescending(invoice => invoice.InvoiceDate).ThenByDescending(invoice => invoice.InvoiceNumber),
                _ => query.OrderByDescending(invoice => invoice.InvoiceDate).ThenByDescending(invoice => invoice.InvoiceId)
            };

            var invoices = await query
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
                    data = invoices
                },
                traceId: HttpContext.TraceIdentifier));
        }

        [HttpGet("next-number")]
        public async Task<IActionResult> GetNextInvoiceNumber(
            [FromQuery] DateTime? invoiceDate = null,
            CancellationToken cancellationToken = default)
        {
            var effectiveDate = invoiceDate ?? DateTime.UtcNow;
            var previewNumber = await PreviewNextInvoiceNumberAsync(effectiveDate, cancellationToken);

            return Ok(ApiResponse<object>.Ok(
                new
                {
                    invoiceNumber = previewNumber,
                    provisional = true,
                    invoiceDate = effectiveDate.ToString("yyyy-MM-dd")
                },
                traceId: HttpContext.TraceIdentifier));
        }

        [HttpPost]
        public async Task<IActionResult> CreateInvoice(
            [FromBody] InvoiceDto dto,
            CancellationToken cancellationToken)
        {
            if (dto == null)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Invoice payload is required.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var requestedType = string.IsNullOrWhiteSpace(dto.InvoiceType)
                ? "SALES"
                : dto.InvoiceType.Trim().ToUpperInvariant();

            if (requestedType != "SALES")
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Proforma invoices must be created via /api/ProformaInvoices and cannot generate official sales invoices.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var rawMobile = dto.CustomerMobile?.Trim();
            var mobileDigits = System.Text.RegularExpressions.Regex.Replace(rawMobile ?? "", @"\D", "");

            if (dto.CustomerId.GetValueOrDefault() <= 0)
            {
                if (string.IsNullOrWhiteSpace(dto.CustomerName))
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "Customer Name is required.",
                        traceId: HttpContext.TraceIdentifier));
                }

                if (string.IsNullOrWhiteSpace(rawMobile) || mobileDigits.Length < 10)
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "A valid Customer Mobile Number (minimum 10 digits) is required.",
                        traceId: HttpContext.TraceIdentifier));
                }
            }

            if (dto.Items == null || dto.Items.Count == 0)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "At least one invoice item is required.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var lines = dto.Items
                .Select(item =>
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

                    return new InvoiceLineDraft(
                        item.ProductId,
                        item.VariantId,
                        item.Quantity,
                        item.Price,
                        discPercent,
                        discAmount,
                        taxPercent,
                        taxAmount,
                        lineTotal);
                })
                .ToList();

            var invalidLine = lines.FirstOrDefault(item =>
                item.ProductId <= 0 ||
                item.Quantity <= 0 ||
                item.Price < 0 ||
                item.DiscountPercent < 0 ||
                item.DiscountPercent > 100 ||
                item.TaxPercent < 0);

            if (invalidLine != null)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Each invoice item must include a valid product, quantity greater than zero, non-negative unit price, valid discount (0-100%), and non-negative tax.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var total = lines.Sum(item => item.LineTotal);

            if (total <= 0)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Invoice total must be greater than zero.",
                    traceId: HttpContext.TraceIdentifier));
            }

            if (dto.PaidAmount < 0)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Paid amount cannot be negative.",
                    traceId: HttpContext.TraceIdentifier));
            }

            if (dto.PaidAmount > total)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Paid amount cannot exceed invoice total.",
                    traceId: HttpContext.TraceIdentifier));
            }


            if (dto.PaidAmount > 0 &&
    !string.IsNullOrWhiteSpace(dto.PaymentMethod))
            {
                var allowedPaymentMethods = new[]
                {
        "Cash",
        "Bank Transfer",
        "UPI",
        "Card",
        "Cheque"
    };

                var isValidPaymentMethod = allowedPaymentMethods
                    .Any(x => string.Equals(
                        x,
                        dto.PaymentMethod.Trim(),
                        StringComparison.OrdinalIgnoreCase));

                if (!isValidPaymentMethod)
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "Invalid payment method. Allowed values are Cash, Bank Transfer, UPI, Card, and Cheque.",
                        traceId: HttpContext.TraceIdentifier));
                }
            }



            var openingPaymentReference = dto.ReferenceNumber?.Trim();
            if (dto.PaidAmount > 0 && !string.IsNullOrWhiteSpace(openingPaymentReference))
            {
                var normalizedReference = openingPaymentReference.ToLowerInvariant();
                var referenceExists = await _context.CustomerPayments
                    .AsNoTracking()
                    .AnyAsync(payment =>
                        !payment.IsCancelled &&
                        payment.ReferenceNumber != null &&
                        payment.ReferenceNumber.ToLower() == normalizedReference,
                        cancellationToken);

                if (referenceExists)
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "Payment reference number already exists.",
                        traceId: HttpContext.TraceIdentifier));
                }
            }

            var invoiceDate = dto.InvoiceDate ?? DateTime.UtcNow;

            if (dto.DueDate.HasValue && dto.DueDate.Value.Date < invoiceDate.Date)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Due date cannot be before invoice date.",
                    traceId: HttpContext.TraceIdentifier));
            }

            // Warehouse selection:
            // null or 0 = All Warehouses
            // positive value = specific warehouse
            var selectedWarehouseId = dto.WarehouseId.GetValueOrDefault();

            if (selectedWarehouseId < 0)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Invalid warehouse selection.",
                    traceId: HttpContext.TraceIdentifier));
            }

            if (selectedWarehouseId > 0)
            {
                var warehouseExists = await _context.Warehouses
                    .AsNoTracking()
                    .AnyAsync(
                        warehouse => warehouse.WarehouseId == selectedWarehouseId,
                        cancellationToken);

                if (!warehouseExists)
                {
                    return BadRequest(ApiResponse<object>.Fail(
                        "Selected warehouse was not found.",
                        traceId: HttpContext.TraceIdentifier));
                }
            }

            int? warehouseId = selectedWarehouseId > 0
                ? selectedWarehouseId
                : null;

            var productIds = lines
                .Select(item => item.ProductId)
                .Distinct()
                .ToList();

            var productsById = await _context.Products
                .Where(product => productIds.Contains(product.ProductId) && !product.IsDeleted)
                .ToDictionaryAsync(product => product.ProductId, cancellationToken);

            var missingProductId = productIds.FirstOrDefault(productId => !productsById.ContainsKey(productId));
            if (missingProductId > 0)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    $"Selected product {missingProductId} was not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var variantIds = lines
                .Where(item => item.VariantId.HasValue)
                .Select(item => item.VariantId!.Value)
                .Distinct()
                .ToList();

            if (variantIds.Count > 0)
            {
                var variants = await _context.ProductVariants
                    .Where(variant => variantIds.Contains(variant.VariantId))
                    .ToListAsync(cancellationToken);

                foreach (var line in lines.Where(item => item.VariantId.HasValue))
                {
                    var variant = variants.FirstOrDefault(item => item.VariantId == line.VariantId!.Value);

                    if (variant == null || variant.ProductId != line.ProductId)
                    {
                        return BadRequest(ApiResponse<object>.Fail(
                            $"Selected variant {line.VariantId} is not valid for product {line.ProductId}.",
                            traceId: HttpContext.TraceIdentifier));
                    }
                }
            }

            foreach (var demand in lines
                .GroupBy(item => new { item.ProductId, item.VariantId })
                .Select(group => new StockDemand(
                    group.Key.ProductId,
                    group.Key.VariantId,
                    group.Sum(item => item.Quantity))))
            {
                var stockQuery = _context.Stocks
                    .Where(stock => stock.ProductId == demand.ProductId);

                if (warehouseId.HasValue)
                {
                    stockQuery = stockQuery.Where(
                        stock => stock.WarehouseId == warehouseId.Value);
                }

                if (demand.VariantId.HasValue)
                {
                    stockQuery = stockQuery.Where(stock => stock.VariantId == demand.VariantId);
                }

                var availableQuantity = await stockQuery
                    .SumAsync(stock => (decimal?)stock.Quantity, cancellationToken) ?? 0;

                if (availableQuantity < demand.Quantity)
                {
                    var productName = productsById[demand.ProductId].Name;

                    return BadRequest(ApiResponse<object>.Fail(
                        $"Insufficient stock for {productName}. Available: {availableQuantity}, requested: {demand.Quantity}.",
                        traceId: HttpContext.TraceIdentifier));
                }
            }

            await using var transaction = await _context.Database.BeginTransactionAsync(cancellationToken);

            try
            {
                var now = DateTime.UtcNow;

                ProformaInvoice? sourceProforma = null;
                if (dto.ProformaInvoiceId.HasValue && dto.ProformaInvoiceId.Value > 0)
                {
                    sourceProforma = await _context.ProformaInvoices
                        .FromSqlRaw(
                            "SELECT * FROM proforma_invoices WHERE proforma_id = {0} FOR UPDATE",
                            dto.ProformaInvoiceId.Value)
                        .FirstOrDefaultAsync(cancellationToken);

                    if (sourceProforma == null || sourceProforma.IsDeleted)
                    {
                        await transaction.RollbackAsync(cancellationToken);
                        return NotFound(ApiResponse<object>.Fail(
                            "Source proforma invoice was not found.",
                            traceId: HttpContext.TraceIdentifier));
                    }

                    if (string.Equals(sourceProforma.Status, "Converted", StringComparison.OrdinalIgnoreCase) ||
                        sourceProforma.ConvertedInvoiceId.HasValue)
                    {
                        await transaction.RollbackAsync(cancellationToken);
                        return Conflict(ApiResponse<object>.Fail(
                            "This proforma invoice has already been converted to a Sales Invoice.",
                            traceId: HttpContext.TraceIdentifier));
                    }
                }

                // =========================================================
                // CUSTOMER RESOLUTION & PERSISTENCE (Requirement 2 & 6)
                // =========================================================
                Customer? customer = null;
                var customerId = dto.CustomerId.GetValueOrDefault();

                if (customerId > 0)
                {
                    customer = await _context.Customers
                        .FirstOrDefaultAsync(c => c.CustomerId == customerId, cancellationToken);
                }

                if (customer == null && !string.IsNullOrWhiteSpace(rawMobile))
                {
                    var normalized10 = mobileDigits.Length >= 10
                        ? mobileDigits.Substring(mobileDigits.Length - 10)
                        : mobileDigits;

                    var candidateCustomers = await _context.Customers
                        .Where(c => c.Phone != null && c.Phone != "")
                        .ToListAsync(cancellationToken);

                    customer = candidateCustomers.FirstOrDefault(c =>
                    {
                        var cDigits = System.Text.RegularExpressions.Regex.Replace(c.Phone ?? "", @"\D", "");
                        return cDigits == mobileDigits || (cDigits.Length >= 10 && cDigits.EndsWith(normalized10));
                    });
                }

                if (customer != null)
                {
                    // Existing customer found: reuse and update details where appropriate
                    if (!string.IsNullOrWhiteSpace(dto.CustomerName) && dto.CustomerName.Trim() != customer.Name)
                    {
                        customer.Name = dto.CustomerName.Trim();
                    }
                    if (!string.IsNullOrWhiteSpace(rawMobile))
                    {
                        customer.Phone = rawMobile;
                    }
                    customer.UpdatedAt = now;

                    if (!string.IsNullOrWhiteSpace(dto.BillingAddress))
                    {
                        var existingAddr = await _context.CustomerAddresses
                            .FirstOrDefaultAsync(a => a.CustomerId == customer.CustomerId && a.AddressType == "billing", cancellationToken);
                        if (existingAddr != null)
                        {
                            existingAddr.AddressLine = dto.BillingAddress.Trim();
                        }
                        else
                        {
                            _context.CustomerAddresses.Add(new CustomerAddress
                            {
                                CustomerId = customer.CustomerId,
                                AddressType = "billing",
                                AddressLine = dto.BillingAddress.Trim(),
                                IsPrimary = true
                            });
                        }
                    }
                }
                else
                {
                    // Customer does not exist: automatically create new customer record
                    customer = new Customer
                    {
                        CustomerCode = $"TMP-{Guid.NewGuid():N}",
                        Name = !string.IsNullOrWhiteSpace(dto.CustomerName) ? dto.CustomerName.Trim() : "Valued Customer",
                        Phone = rawMobile,
                        Email = null,
                        Status = "Active",
                        CreditLimit = 0,
                        OutstandingBalance = 0,
                        CreatedAt = now,
                        UpdatedAt = now
                    };

                    _context.Customers.Add(customer);
                    await _context.SaveChangesAsync(cancellationToken);

                    customer.CustomerCode = $"CUST-{customer.CustomerId:D6}";

                    if (!string.IsNullOrWhiteSpace(dto.BillingAddress))
                    {
                        _context.CustomerAddresses.Add(new CustomerAddress
                        {
                            CustomerId = customer.CustomerId,
                            AddressType = "billing",
                            AddressLine = dto.BillingAddress.Trim(),
                            IsPrimary = true
                        });
                    }

                    _context.CustomerActivities.Add(new CustomerActivity
                    {
                        CustomerId = customer.CustomerId,
                        ActivityType = "CREATE",
                        Description = $"Customer {customer.Name} registered via POS Invoice creation",
                        CreatedAt = now
                    });

                    await _context.SaveChangesAsync(cancellationToken);
                }

                // =========================================================
                // BUSINESS DETAILS SNAPSHOT (Requirement 5)
                // =========================================================
                var systemSettings = await _context.SystemSettings
                    .AsNoTracking()
                    .FirstOrDefaultAsync(cancellationToken);

                var snapBusinessName = !string.IsNullOrWhiteSpace(dto.BusinessName)
                    ? dto.BusinessName.Trim()
                    : (systemSettings?.CompanyName ?? "IMS Business");

                var snapBusinessOwnerName = !string.IsNullOrWhiteSpace(dto.BusinessOwnerName)
                    ? dto.BusinessOwnerName.Trim()
                    : (systemSettings?.BusinessOwnerName ?? "");

                var snapBusinessMobile = !string.IsNullOrWhiteSpace(dto.BusinessMobile)
                    ? dto.BusinessMobile.Trim()
                    : (systemSettings?.CompanyPhone ?? "");

                var snapBusinessEmail = !string.IsNullOrWhiteSpace(dto.BusinessEmail)
                    ? dto.BusinessEmail.Trim()
                    : (systemSettings?.CompanyEmail ?? "");

                var snapBusinessAddress = !string.IsNullOrWhiteSpace(dto.BusinessAddress)
                    ? dto.BusinessAddress.Trim()
                    : (systemSettings?.CompanyAddress ?? "");

                var snapBusinessGst = !string.IsNullOrWhiteSpace(dto.BusinessGstNumber)
                    ? dto.BusinessGstNumber.Trim()
                    : (systemSettings?.GstNumber ?? "");

                // Snapshot Customer Details (Requirement 6)
                var snapCustomerName = !string.IsNullOrWhiteSpace(dto.CustomerName)
                    ? dto.CustomerName.Trim()
                    : customer.Name;

                var snapCustomerMobile = !string.IsNullOrWhiteSpace(rawMobile)
                    ? rawMobile
                    : (customer.Phone ?? "");

                var snapBillingAddress = !string.IsNullOrWhiteSpace(dto.BillingAddress)
                    ? dto.BillingAddress.Trim()
                    : null;

                var balance = total - dto.PaidAmount;
                var status = ResolveInvoiceStatus(dto.PaidAmount, balance, dto.DueDate);
                var invoiceNumber = await AllocateInvoiceNumberAsync(invoiceDate, cancellationToken);
                var outstandingBeforeInvoice = customer.OutstandingBalance;
                var outstandingAfterInvoiceDebit = outstandingBeforeInvoice + total;
                var outstandingAfterOpeningPayment = outstandingBeforeInvoice + balance;

                var invoice = new Invoice
                {
                    SoId = dto.SoId,
                    CustomerId = customer.CustomerId,
                    WarehouseId = warehouseId,
                    InvoiceType = "SALES",

                    BusinessName = snapBusinessName,
                    BusinessOwnerName = snapBusinessOwnerName,
                    BusinessMobile = snapBusinessMobile,
                    BusinessEmail = snapBusinessEmail,
                    BusinessAddress = snapBusinessAddress,
                    BusinessGstNumber = snapBusinessGst,

                    CustomerName = snapCustomerName,
                    CustomerMobile = snapCustomerMobile,
                    BillingAddress = snapBillingAddress,
                    Notes = string.IsNullOrWhiteSpace(dto.Notes) ? null : dto.Notes.Trim(),
                    ProformaInvoiceId = sourceProforma?.ProformaId,

                    InvoiceNumber = invoiceNumber,
                    InvoiceDate = invoiceDate,
                    DueDate = dto.DueDate,
                    Status = status,
                    TotalAmount = total,
                    PaidAmount = dto.PaidAmount,
                    BalanceAmount = balance
                };

                _context.Invoices.Add(invoice);
                await _context.SaveChangesAsync(cancellationToken);

                if (sourceProforma != null)
                {
                    sourceProforma.Status = "Converted";
                    sourceProforma.ConvertedInvoiceId = invoice.InvoiceId;
                    sourceProforma.ConvertedAt = now;
                    sourceProforma.UpdatedAt = now;

                    await _auditLogService.LogAsync(
                        "CONVERT_PROFORMA_TO_INVOICE",
                        "Sales",
                        sourceProforma.ProformaId,
                        $"Proforma invoice #{sourceProforma.ProformaId} converted to Sales Invoice {invoice.InvoiceNumber}",
                        "proforma_invoices",
                        cancellationToken);
                }

                foreach (var line in lines)
                {
                    _context.InvoiceItems.Add(new InvoiceItem
                    {
                        InvoiceId = invoice.InvoiceId,
                        ProductId = line.ProductId,
                        VariantId = line.VariantId,
                        Quantity = line.Quantity,
                        Price = line.Price,
                        DiscountPercent = line.DiscountPercent,
                        DiscountAmount = line.DiscountAmount,
                        Total = line.LineTotal,
                        TaxPercent = line.TaxPercent,
                        TaxAmount = line.TaxAmount
                    });

                    await DeductStockForInvoiceLine(
                        invoice,
                        line,
                        productsById[line.ProductId],
                        now,
                        cancellationToken);
                }

                foreach (var productId in productIds)
                {
                    productsById[productId].UpdatedAt = now;
                }

                customer.OutstandingBalance = outstandingAfterOpeningPayment;
                customer.UpdatedAt = now;

                _context.CustomerLedgers.Add(new CustomerLedger
                {
                    CustomerId = customer.CustomerId,
                    TransactionType = "invoice",
                    TransactionId = invoice.InvoiceId,
                    Debit = total,
                    Credit = 0,
                    Balance = outstandingAfterInvoiceDebit,
                    CreatedAt = now
                });

                CustomerPayment? openingPayment = null;
                if (dto.PaidAmount > 0)
                {
                    // PaidAmount entered during invoice creation is a real receipt.
                    // Persist it as a customer payment so Payments, invoice status,
                    // ledger, and customer balance all use the same transaction record.
                    openingPayment = new CustomerPayment
                    {
                        CustomerId = customer.CustomerId,
                        InvoiceId = invoice.InvoiceId,
                        Amount = dto.PaidAmount,
                        PaymentDate = invoiceDate,
                        PaymentMethod = dto.PaymentMethod?.Trim(),
                        ReferenceNumber = openingPaymentReference,
                        Notes = $"Opening payment recorded during invoice {invoice.InvoiceNumber} creation."
                    };

                    _context.CustomerPayments.Add(openingPayment);

                    _context.CustomerActivities.Add(new CustomerActivity
                    {
                        CustomerId = customer.CustomerId,
                        ActivityType = "PAYMENT",
                        Description = $"Opening payment of {dto.PaidAmount:0.00} recorded for invoice {invoice.InvoiceNumber}",
                        CreatedAt = now
                    });
                }

                _context.CustomerActivities.Add(new CustomerActivity
                {
                    CustomerId = customer.CustomerId,
                    ActivityType = "INVOICE",
                    Description = $"Invoice {invoice.InvoiceNumber} created",
                    CreatedAt = now
                });

                _context.Notifications.Add(new Notification
                {
                    Title = "Invoice Created",
                    Message = $"Invoice {invoice.InvoiceNumber} created for {customer.Name}.",
                    Type = balance > 0 ? "action" : "info",
                    IsRead = false,
                    CreatedAt = now
                });

                await _auditLogService.LogAsync(
                    "CREATE_INVOICE",
                    "Sales",
                    invoice.InvoiceId,
                    $"Invoice {invoice.InvoiceNumber} created",
                    "invoices",
                    cancellationToken);

                await _context.SaveChangesAsync(cancellationToken);

                if (openingPayment != null)
                {
                    _context.CustomerLedgers.Add(new CustomerLedger
                    {
                        CustomerId = customer.CustomerId,
                        TransactionType = "payment",
                        TransactionId = openingPayment.PaymentId,
                        Debit = 0,
                        Credit = dto.PaidAmount,
                        Balance = outstandingAfterOpeningPayment,
                        CreatedAt = now
                    });

                    await _auditLogService.LogAsync(
                        "CUSTOMER_PAYMENT_CREATED_FROM_INVOICE",
                        "Payments",
                        openingPayment.PaymentId,
                        $"Opening payment recorded for invoice {invoice.InvoiceNumber}",
                        "customer_payments",
                        cancellationToken);

                    await _context.SaveChangesAsync(cancellationToken);
                }

                await transaction.CommitAsync(cancellationToken);

                var createdInvoice = await GetInvoiceResponseAsync(invoice.InvoiceId, cancellationToken);

                return CreatedAtAction(
                    nameof(GetInvoice),
                    new { id = invoice.InvoiceId },
                    ApiResponse<object>.Ok(
                        createdInvoice,
                        "Invoice created successfully.",
                        HttpContext.TraceIdentifier));
            }
            catch (DbUpdateException exception)
            {
                await transaction.RollbackAsync(cancellationToken);
                LogDbUpdateException(exception, "Invoice create failed.");

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetDbUpdateUserMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
            catch (Exception exception)
            {
                await transaction.RollbackAsync(cancellationToken);
                _logger.LogError(
                    exception,
                    "Invoice create failed. InnerException: {InnerException}. TraceId: {TraceId}",
                    exception.InnerException?.ToString() ?? "No inner exception",
                    HttpContext.TraceIdentifier);

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetInnermostMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetInvoice(int id, CancellationToken cancellationToken)
        {
            var invoice = await GetInvoiceResponseAsync(id, cancellationToken);

            if (invoice == null)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Invoice not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            return Ok(ApiResponse<object>.Ok(
                invoice,
                traceId: HttpContext.TraceIdentifier));
        }

        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteInvoice(int id, [FromBody] CancelTransactionDto? dto, CancellationToken cancellationToken)
            => await CancelInvoice(id, dto, cancellationToken);

        [HttpPost("{id:int}/cancel")]
        public async Task<IActionResult> CancelInvoice(int id, [FromBody] CancelTransactionDto? dto, CancellationToken cancellationToken)
        {
            var invoice = await _context.Invoices
                .Include(item => item.InvoiceItems!)
                .FirstOrDefaultAsync(item => item.InvoiceId == id, cancellationToken);

            if (invoice == null)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Invoice not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            if (invoice.IsCancelled)
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Invoice is already cancelled.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var hasPayments = await _context.CustomerPayments
                .AsNoTracking()
                .AnyAsync(item =>
                    item.InvoiceId == id &&
                    !item.IsCancelled,
                    cancellationToken);

            if (hasPayments || invoice.PaidAmount > 0)
            {
                return Conflict(ApiResponse<object>.Fail(
                    "Invoice has payment history. Void related payments before cancelling the invoice.",
                    traceId: HttpContext.TraceIdentifier));
            }

            await using var transaction = await _context.Database.BeginTransactionAsync(cancellationToken);

            try
            {
                var now = DateTime.UtcNow;
                var movements = await _context.StockMovements
                    .Where(item =>
                        item.ReferenceId == id &&
                        item.ReferenceType == "invoice")
                    .ToListAsync(cancellationToken);

                foreach (var movement in movements)
                {
                    var stock = await _context.Stocks
                        .FirstOrDefaultAsync(item =>
                            item.ProductId == movement.ProductId &&
                            item.VariantId == movement.VariantId &&
                            item.WarehouseId == movement.WarehouseId,
                            cancellationToken);

                    if (stock == null)
                    {
                        stock = new Stock
                        {
                            ProductId = movement.ProductId,
                            VariantId = movement.VariantId,
                            WarehouseId = movement.WarehouseId,
                            Quantity = 0,
                            ReservedQuantity = 0
                        };

                        _context.Stocks.Add(stock);
                    }

                    var openingQty = stock.Quantity;
                    stock.Quantity += movement.Quantity;
                    _context.StockMovements.Add(new StockMovement
                    {
                        ProductId = movement.ProductId,
                        VariantId = movement.VariantId,
                        WarehouseId = movement.WarehouseId,
                        MovementType = movement.MovementType,
                        Quantity = -movement.Quantity,
                        ReferenceId = invoice.InvoiceId,
                        ReferenceType = "invoice_reversal",
                        Notes = $"Reversal for invoice {invoice.InvoiceNumber}",
                        CreatedAt = now
                    });

                    _context.StockLedgers.Add(new StockLedger
                    {
                        ProductId = movement.ProductId,
                        VariantId = movement.VariantId,
                        WarehouseId = movement.WarehouseId,
                        OpeningQty = openingQty,
                        ChangeQty = movement.Quantity,
                        ClosingQty = stock.Quantity,
                        TransactionType = "invoice_reversal",
                        TransactionId = invoice.InvoiceId,
                        CreatedAt = now
                    });
                }

                var itemProductIds = invoice.InvoiceItems?
                    .Where(item => item.ProductId.HasValue)
                    .Select(item => item.ProductId!.Value)
                    .Distinct()
                    .ToList() ?? new List<int>();

                if (itemProductIds.Count > 0)
                {
                    var products = await _context.Products
                        .Where(product => itemProductIds.Contains(product.ProductId))
                        .ToListAsync(cancellationToken);

                    foreach (var product in products)
                    {
                        product.UpdatedAt = now;
                    }
                }

                if (invoice.CustomerId.HasValue)
                {
                    var customer = await _context.Customers
                        .FirstOrDefaultAsync(item => item.CustomerId == invoice.CustomerId.Value, cancellationToken);

                    if (customer != null)
                    {
                        customer.OutstandingBalance = Math.Max(
                            customer.OutstandingBalance - invoice.BalanceAmount,
                            0);
                        customer.UpdatedAt = now;
                    }

                    _context.CustomerLedgers.Add(new CustomerLedger
                    {
                        CustomerId = customer?.CustomerId ?? invoice.CustomerId.Value,
                        TransactionType = "invoice_cancel",
                        TransactionId = invoice.InvoiceId,
                        Debit = 0,
                        Credit = invoice.BalanceAmount,
                        Balance = customer?.OutstandingBalance ?? 0,
                        CreatedAt = now
                    });
                }

                invoice.Status = "Cancelled";
                invoice.IsCancelled = true;
                invoice.CancelledAt = now;
                invoice.CancellationReason = dto?.Reason;

                await _auditLogService.LogAsync(
                    "DELETE_INVOICE",
                    "Sales",
                    invoice.InvoiceId,
                    $"Invoice {invoice.InvoiceNumber} cancelled",
                    "invoices",
                    cancellationToken);

                await _context.SaveChangesAsync(cancellationToken);
                await transaction.CommitAsync(cancellationToken);

                return Ok(ApiResponse<object>.Ok(
                    new { invoiceId = id },
                    "Invoice cancelled successfully.",
                    HttpContext.TraceIdentifier));
            }
            catch (DbUpdateException exception)
            {
                await transaction.RollbackAsync(cancellationToken);
                LogDbUpdateException(exception, "Invoice cancel failed.");

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        GetDbUpdateUserMessage(exception),
                        traceId: HttpContext.TraceIdentifier));
            }
            catch (Exception exception)
            {
                await transaction.RollbackAsync(cancellationToken);
                _logger.LogError(
                    exception,
                    "Invoice cancel failed. InnerException: {InnerException}. TraceId: {TraceId}",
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
        public async Task<IActionResult> DownloadInvoicePdf(int id, CancellationToken cancellationToken)
        {
            var invoice = await FindInvoiceWithDetailsAsync(id, cancellationToken);

            if (invoice == null)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Invoice not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            var pdfBytes = _pdfService.GenerateInvoicePdf(invoice);

            return File(
                pdfBytes,
                "application/pdf",
                $"{invoice.InvoiceNumber}.pdf");
        }

        [HttpPost("{id:int}/send-email")]
        public async Task<IActionResult> SendInvoiceEmail(int id, CancellationToken cancellationToken)
        {
            var invoice = await FindInvoiceWithDetailsAsync(id, cancellationToken);

            if (invoice == null)
            {
                return NotFound(ApiResponse<object>.Fail(
                    "Invoice not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            if (invoice.Customer == null ||
                string.IsNullOrWhiteSpace(invoice.Customer.Email))
            {
                return BadRequest(ApiResponse<object>.Fail(
                    "Customer email not found.",
                    traceId: HttpContext.TraceIdentifier));
            }

            try
            {
                var pdfBytes = _pdfService.GenerateInvoicePdf(invoice);
                var body = $@"
                    <h2>Invoice from IMS</h2>
                    <p>Dear {invoice.Customer.Name},</p>
                    <p>Please find attached your invoice <b>{invoice.InvoiceNumber}</b>.</p>
                    <p>Total Amount: {invoice.TotalAmount}</p>
                    <br/>
                    <p>Thank you for doing business with us.</p>";

                await _emailService.SendEmailAsync(
                    invoice.Customer.Email,
                    $"Invoice {invoice.InvoiceNumber}",
                    body,
                    pdfBytes,
                    $"{invoice.InvoiceNumber}.pdf");

                return Ok(ApiResponse<object>.Ok(
                    new { invoice.InvoiceId, invoice.InvoiceNumber },
                    "Invoice email sent successfully.",
                    HttpContext.TraceIdentifier));
            }
            catch (Exception exception)
            {
                _logger.LogError(
                    exception,
                    "Invoice email send failed. InnerException: {InnerException}. TraceId: {TraceId}",
                    exception.InnerException?.ToString() ?? "No inner exception",
                    HttpContext.TraceIdentifier);

                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    ApiResponse<object>.Fail(
                        $"Invoice email could not be sent. {GetInnermostMessage(exception)}",
                        traceId: HttpContext.TraceIdentifier));
            }
        }

        private async Task DeductStockForInvoiceLine(
            Invoice invoice,
            InvoiceLineDraft line,
            Product product,
            DateTime createdAt,
            CancellationToken cancellationToken)
        {
            var remainingQuantity = line.Quantity;
            var stockQuery = _context.Stocks
                .Where(stock =>
                    stock.ProductId == line.ProductId &&
                    stock.Quantity > 0);

            if (invoice.WarehouseId.HasValue)
            {
                stockQuery = stockQuery.Where(
                    stock => stock.WarehouseId == invoice.WarehouseId.Value);
            }

            if (line.VariantId.HasValue)
            {
                stockQuery = stockQuery.Where(stock => stock.VariantId == line.VariantId);
            }

            var stocks = await stockQuery
                .OrderByDescending(stock => stock.Quantity)
                .ThenBy(stock => stock.WarehouseId)
                .ToListAsync(cancellationToken);

            foreach (var stock in stocks)
            {
                if (remainingQuantity <= 0)
                {
                    break;
                }

                var deductedQuantity = Math.Min(stock.Quantity, remainingQuantity);
                var openingQty = stock.Quantity;

                stock.Quantity -= deductedQuantity;
                remainingQuantity -= deductedQuantity;

                _context.StockMovements.Add(new StockMovement
                {
                    ProductId = line.ProductId,
                    VariantId = stock.VariantId,
                    WarehouseId = stock.WarehouseId,
                    MovementType = InvoiceSaleMovementType,
                    Quantity = deductedQuantity,
                    ReferenceId = invoice.InvoiceId,
                    ReferenceType = "invoice",
                    Notes = $"Stock deducted for invoice {invoice.InvoiceNumber}",
                    CreatedAt = createdAt
                });

                _context.StockLedgers.Add(new StockLedger
                {
                    ProductId = line.ProductId,
                    VariantId = stock.VariantId,
                    WarehouseId = stock.WarehouseId,
                    OpeningQty = openingQty,
                    ChangeQty = -deductedQuantity,
                    ClosingQty = stock.Quantity,
                    TransactionType = InvoiceSaleMovementType,
                    TransactionId = invoice.InvoiceId,
                    CreatedAt = createdAt
                });

                if (stock.Quantity <= (decimal)(product.ReorderLevel ?? 10))
                {
                    _context.Notifications.Add(new Notification
                    {
                        Title = "Low Stock Alert",
                        Message = $"{product.Name} stock is low. Remaining quantity: {stock.Quantity}",
                        Type = "warning",
                        IsRead = false,
                        CreatedAt = createdAt
                    });
                }
            }

            if (remainingQuantity > 0)
            {
                throw new InvalidOperationException(
                    $"Insufficient stock for {product.Name}. Remaining shortage: {remainingQuantity}.");
            }
        }

        private async Task<object?> GetInvoiceResponseAsync(int id, CancellationToken cancellationToken)
        {
            var invoice = await FindInvoiceWithDetailsAsync(id, cancellationToken);

            return invoice == null ? null : await ToInvoiceResponse(invoice, cancellationToken);
        }

        private async Task<Invoice?> FindInvoiceWithDetailsAsync(int id, CancellationToken cancellationToken)
        {
            return await _context.Invoices
                .AsNoTracking()
                .Include(invoice => invoice.Customer)
                .Include(invoice => invoice.Warehouse)
                .Include(invoice => invoice.InvoiceItems!)
                    .ThenInclude(item => item.Product)
                .FirstOrDefaultAsync(invoice => invoice.InvoiceId == id, cancellationToken);
        }

        private async Task<object> ToInvoiceResponse(
    Invoice invoice,
    CancellationToken cancellationToken)
        {
            var returnRows = await (
                from salesReturn in _context.SalesReturns.AsNoTracking()
                join returnItem in _context.SalesReturnItems.AsNoTracking()
                    on salesReturn.SalesReturnId equals returnItem.SalesReturnId
                where salesReturn.InvoiceId == invoice.InvoiceId &&
                    (salesReturn.Status == "Processed" || salesReturn.Status == "Refunded")
                select new
                {
                    ReturnId = salesReturn.SalesReturnId,
                    ReturnNumber = string.IsNullOrEmpty(salesReturn.ReturnNumber)
                        ? $"RET-{salesReturn.SalesReturnId:000}"
                        : salesReturn.ReturnNumber,
                    salesReturn.Status,
                    TotalAmount = (decimal?)salesReturn.GrandTotal,
                    returnItem.ProductId,
                    returnItem.VariantId,
                    Quantity = (decimal?)returnItem.ReturnQuantity,
                    Price = (decimal?)returnItem.Price
                }
            ).ToListAsync(cancellationToken);

            var items = invoice.InvoiceItems?
                .Select(item =>
                {
                    var matchingReturns = returnRows
                        .Where(returnItem =>
                            returnItem.ProductId == item.ProductId &&
                            returnItem.VariantId == item.VariantId)
                        .ToList();

                    var returnedQuantity = matchingReturns
                        .Sum(returnItem => returnItem.Quantity ?? 0);

                    var returnReferences = matchingReturns
                        .Select(returnItem => returnItem.ReturnNumber)
                        .Distinct()
                        .ToList();

                    return new
                    {
                        item.Id,
                        item.InvoiceId,
                        item.ProductId,
                        ProductName = item.Product?.Name ?? "Unknown product",
                        ProductSku = item.Product?.SKU,
                        ProductImageUrl = item.Product?.ImageUrl,
                        item.VariantId,
                        item.Quantity,
                        item.Price,
                        item.DiscountPercent,
                        item.DiscountAmount,
                        item.TaxPercent,
                        item.TaxAmount,
                        item.Total,
                        ReturnedQuantity = returnedQuantity,
                        ReturnedAmount = matchingReturns.Sum(
                            returnItem => (returnItem.Quantity ?? 0) *
                                          (returnItem.Price ?? 0)),
                        ReturnReferences = returnReferences
                    };
                })
                .Cast<object>()
                .ToList() ?? new List<object>();

            var returnedAmount = returnRows
                .Sum(item => item.TotalAmount ?? 0);

            // Get payment method from the related CustomerPayment record
            var paymentMethod = await _context.CustomerPayments
                .AsNoTracking()
                .Where(payment =>
                    payment.InvoiceId == invoice.InvoiceId &&
                    !payment.IsCancelled)
                .OrderBy(payment => payment.PaymentId)
                .Select(payment => payment.PaymentMethod)
                .FirstOrDefaultAsync(cancellationToken);

            return new
            {
                Id = invoice.InvoiceId,
                invoice.InvoiceId,
                invoice.SoId,
                invoice.CustomerId,
                invoice.WarehouseId,

                CustomerName = !string.IsNullOrEmpty(invoice.CustomerName)
                    ? invoice.CustomerName
                    : (invoice.Customer?.Name ?? "No customer"),
                CustomerPhone = !string.IsNullOrEmpty(invoice.CustomerMobile)
                    ? invoice.CustomerMobile
                    : invoice.Customer?.Phone,
                CustomerMobile = !string.IsNullOrEmpty(invoice.CustomerMobile)
                    ? invoice.CustomerMobile
                    : invoice.Customer?.Phone,
                CustomerEmail = invoice.Customer?.Email,
                BillingAddress = !string.IsNullOrEmpty(invoice.BillingAddress)
                    ? invoice.BillingAddress
                    : null,

                BusinessName = invoice.BusinessName,
                BusinessOwnerName = invoice.BusinessOwnerName,
                BusinessMobile = invoice.BusinessMobile,
                BusinessEmail = invoice.BusinessEmail,
                BusinessAddress = invoice.BusinessAddress,
                BusinessGstNumber = invoice.BusinessGstNumber,
                WarehouseName = invoice.Warehouse?.Name ?? "All Warehouses",

                InvoiceType = invoice.InvoiceType ?? "SALES",
                invoice.Notes,
                invoice.ProformaInvoiceId,
                invoice.InvoiceNumber,
                invoice.InvoiceDate,
                invoice.DueDate,
                invoice.Status,
                invoice.TotalAmount,
                invoice.PaidAmount,
                invoice.BalanceAmount,

                // Payment method from CustomerPayment
                PaymentMethod = paymentMethod ?? "N/A",

                ReturnedAmount = returnedAmount,

                AdjustedOutstanding = Math.Max(
                    0m,
                    invoice.BalanceAmount),

                ReturnStatus = returnedAmount <= 0
                    ? null
                    : returnedAmount >= invoice.TotalAmount
                        ? "Fully Returned"
                        : "Partially Returned",

                ReturnReferences = returnRows
                    .Select(item => item.ReturnNumber)
                    .Distinct()
                    .ToList(),

                ItemCount = items.Count,

                Items = items
            };
        }


        private async Task<string> PreviewNextInvoiceNumberAsync(DateTime invoiceDate, CancellationToken cancellationToken)
        {
            var dateKey = invoiceDate.ToString("yyyyMMdd");
            var prefix = $"INV-{dateKey}-";

            var maxExistingSequence = await GetMaxInvoiceSequenceForPrefixAsync(prefix, cancellationToken);
            var storedSequence = 0;

            try
            {
                var connection = _context.Database.GetDbConnection();
                if (connection.State != ConnectionState.Open)
                {
                    await connection.OpenAsync(cancellationToken);
                }

                await using var cmd = connection.CreateCommand();
                cmd.CommandText = "SELECT last_sequence FROM invoice_number_sequences WHERE date_key = @dateKey LIMIT 1;";
                var p = cmd.CreateParameter();
                p.ParameterName = "@dateKey";
                p.Value = dateKey;
                cmd.Parameters.Add(p);

                var scalar = await cmd.ExecuteScalarAsync(cancellationToken);
                if (scalar != null && scalar != DBNull.Value)
                {
                    storedSequence = Convert.ToInt32(scalar);
                }
            }
            catch
            {
                // Fallback safely to maxExistingSequence if sequence table has not been created yet
            }

            var sequence = Math.Max(maxExistingSequence, storedSequence) + 1;
            while (true)
            {
                var candidate = $"{prefix}{sequence:000}";
                var exists = await _context.Invoices
                    .AsNoTracking()
                    .AnyAsync(invoice => invoice.InvoiceNumber == candidate, cancellationToken);

                if (!exists)
                {
                    return candidate;
                }

                sequence++;
            }
        }

        private async Task<string> AllocateInvoiceNumberAsync(DateTime invoiceDate, CancellationToken cancellationToken)
        {
            var dateKey = invoiceDate.ToString("yyyyMMdd");
            var prefix = $"INV-{dateKey}-";

            var connection = _context.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open)
            {
                await connection.OpenAsync(cancellationToken);
            }

            var currentTransaction = _context.Database.CurrentTransaction?.GetDbTransaction();

            // Ensure a row exists for this date_key and lock it with FOR UPDATE inside the active transaction
            // so concurrent CreateInvoice requests serialize cleanly and rollbacks never consume a sequence number.
            await using (var insertCmd = connection.CreateCommand())
            {
                insertCmd.Transaction = currentTransaction;
                insertCmd.CommandText = "INSERT IGNORE INTO invoice_number_sequences (date_key, last_sequence) VALUES (@dateKey, 0);";
                var p = insertCmd.CreateParameter();
                p.ParameterName = "@dateKey";
                p.Value = dateKey;
                insertCmd.Parameters.Add(p);
                await insertCmd.ExecuteNonQueryAsync(cancellationToken);
            }

            var lockedSequence = 0;
            await using (var lockCmd = connection.CreateCommand())
            {
                lockCmd.Transaction = currentTransaction;
                lockCmd.CommandText = "SELECT last_sequence FROM invoice_number_sequences WHERE date_key = @dateKey FOR UPDATE;";
                var p = lockCmd.CreateParameter();
                p.ParameterName = "@dateKey";
                p.Value = dateKey;
                lockCmd.Parameters.Add(p);
                var scalar = await lockCmd.ExecuteScalarAsync(cancellationToken);
                if (scalar != null && scalar != DBNull.Value)
                {
                    lockedSequence = Convert.ToInt32(scalar);
                }
            }

            var maxExistingSequence = await GetMaxInvoiceSequenceForPrefixAsync(prefix, cancellationToken);
            var sequence = Math.Max(lockedSequence, maxExistingSequence) + 1;

            while (true)
            {
                var candidate = $"{prefix}{sequence:000}";
                var exists = await _context.Invoices
                    .AnyAsync(invoice => invoice.InvoiceNumber == candidate, cancellationToken);

                if (!exists)
                {
                    await using var updateCmd = connection.CreateCommand();
                    updateCmd.Transaction = currentTransaction;
                    updateCmd.CommandText = "UPDATE invoice_number_sequences SET last_sequence = @seq, updated_at = UTC_TIMESTAMP() WHERE date_key = @dateKey;";
                    var seqParam = updateCmd.CreateParameter();
                    seqParam.ParameterName = "@seq";
                    seqParam.Value = sequence;
                    updateCmd.Parameters.Add(seqParam);

                    var keyParam = updateCmd.CreateParameter();
                    keyParam.ParameterName = "@dateKey";
                    keyParam.Value = dateKey;
                    updateCmd.Parameters.Add(keyParam);

                    await updateCmd.ExecuteNonQueryAsync(cancellationToken);
                    return candidate;
                }

                sequence++;
            }
        }

        private async Task<int> GetMaxInvoiceSequenceForPrefixAsync(string prefix, CancellationToken cancellationToken)
        {
            var matchingNumbers = await _context.Invoices
                .AsNoTracking()
                .Where(invoice =>
                    invoice.InvoiceNumber != null &&
                    invoice.InvoiceNumber.StartsWith(prefix))
                .Select(invoice => invoice.InvoiceNumber!)
                .ToListAsync(cancellationToken);

            var maxSequence = 0;
            foreach (var number in matchingNumbers)
            {
                var suffix = number.Length > prefix.Length ? number.Substring(prefix.Length) : string.Empty;
                if (int.TryParse(suffix, out var parsed) && parsed > maxSequence)
                {
                    maxSequence = parsed;
                }
            }

            return maxSequence;
        }

        private static string ResolveInvoiceStatus(decimal paidAmount, decimal balance, DateTime? dueDate)
        {
            if (balance <= 0)
            {
                return "Paid";
            }

            if (paidAmount > 0)
            {
                return "Partially Paid";
            }

            return dueDate.HasValue && dueDate.Value.Date < DateTime.UtcNow.Date ? "Overdue" : "Sent";
        }

        private static string GetDbUpdateUserMessage(DbUpdateException exception)
        {
            var detail = GetInnermostMessage(exception);

            if (detail.Contains("movement_type", StringComparison.OrdinalIgnoreCase))
            {
                return $"Invoice could not be saved because stock movement type is invalid. {detail}";
            }

            if (detail.Contains("status", StringComparison.OrdinalIgnoreCase) &&
                detail.Contains("data truncated", StringComparison.OrdinalIgnoreCase))
            {
                return $"Invoice could not be saved because the invoice status value is not supported by the database schema. {detail}";
            }

            if (detail.Contains("foreign key", StringComparison.OrdinalIgnoreCase) ||
                detail.Contains("constraint", StringComparison.OrdinalIgnoreCase))
            {
                return $"Invoice could not be saved because a selected record is invalid. {detail}";
            }

            if (detail.Contains("duplicate", StringComparison.OrdinalIgnoreCase) ||
                detail.Contains("unique", StringComparison.OrdinalIgnoreCase))
            {
                return $"Invoice could not be saved because duplicate data exists. {detail}";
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

        private void LogDbUpdateException(DbUpdateException exception, string message)
        {
            _logger.LogError(
                exception,
                "{Message} InnerException: {InnerException}. TraceId: {TraceId}",
                message,
                exception.InnerException?.ToString() ?? "No inner exception",
                HttpContext.TraceIdentifier);
        }

        public record InvoiceLineDraft(
            int ProductId,
            int? VariantId,
            decimal Quantity,
            decimal Price,
            decimal DiscountPercent,
            decimal DiscountAmount,
            decimal TaxPercent,
            decimal TaxAmount,
            decimal LineTotal);

        private sealed record StockDemand(
            int ProductId,
            int? VariantId,
            decimal Quantity);
    }
}
