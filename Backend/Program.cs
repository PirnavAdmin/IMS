using System.Text;
using System.Data.Common;
using IMSBackend.Contracts;
using IMSBackend.Data;
using IMSBackend.Infrastructure;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using IMSBackend.Middleware;
using IMSBackend.Services;
using System.Text.Json.Serialization;
using Serilog;
using Serilog.Events;

using IMSBackend.Interfaces;
using IMSBackend.Services.Authentication;

var builder = WebApplication.CreateBuilder(args);

// =========================================================
// SERILOG
// =========================================================

Log.Logger = new LoggerConfiguration()
    .MinimumLevel.Information()
    .MinimumLevel.Override("Microsoft", LogEventLevel.Warning)
    .Enrich.FromLogContext()
    .WriteTo.Console()
    .WriteTo.File(
        "Logs/log-.txt",
        rollingInterval: RollingInterval.Day,
        retainedFileCountLimit: 30)
    .CreateLogger();

builder.Host.UseSerilog();


// =========================================================
// DATABASE
// =========================================================

var connectionString =
    builder.Configuration.GetConnectionString("DefaultConnection");

if (string.IsNullOrWhiteSpace(connectionString))
{
    throw new InvalidOperationException(
        "ConnectionStrings:DefaultConnection is missing.");
}


builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseMySql(
        connectionString,
        new MySqlServerVersion(new Version(8, 0, 0))
    )
);


// =========================================================
// CONTROLLERS
// =========================================================

builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.ReferenceHandler =
            ReferenceHandler.IgnoreCycles;
        options.JsonSerializerOptions.NumberHandling =
            JsonNumberHandling.AllowReadingFromString;
    });

builder.Services.AddHttpContextAccessor();

builder.Services.Configure<ApiBehaviorOptions>(options =>
{
    options.InvalidModelStateResponseFactory = context =>
    {
        var errors = context.ModelState
            .Where(item => item.Value?.Errors.Count > 0)
            .ToDictionary(
                item => item.Key,
                item => item.Value!
                    .Errors
                    .Select(error => error.ErrorMessage)
                    .ToArray());

        return new BadRequestObjectResult(
            ApiResponse<object>.Fail(
                "Validation failed.",
                errors,
                context.HttpContext.TraceIdentifier));
    };
});


// =========================================================
// SWAGGER
// =========================================================

builder.Services.AddEndpointsApiExplorer();

builder.Services.AddSwaggerGen(options =>
{
    options.AddSecurityDefinition(
        "Bearer",
        new OpenApiSecurityScheme
        {
            Name = "Authorization",
            Type = SecuritySchemeType.Http,
            Scheme = "bearer",
            BearerFormat = "JWT",
            In = ParameterLocation.Header,
            Description = "Enter your JWT Access Token only (from the Login response 'data.token').\n" +
                          "• Do NOT include the 'Bearer ' prefix (Swagger adds it automatically).\n" +
                          "• Do NOT enter the Refresh Token (Refresh Token is only used in /api/Auth/refresh-token)."
        });

    options.AddSecurityRequirement(
        new OpenApiSecurityRequirement
        {
            {
                new OpenApiSecurityScheme
                {
                    Reference = new OpenApiReference
                    {
                        Type = ReferenceType.SecurityScheme,
                        Id = "Bearer"
                    }
                },
                Array.Empty<string>()
            }
        });
});


// =========================================================
// CORS
// =========================================================

builder.Services.AddCors(options =>
{
    options.AddPolicy("ConfiguredOrigins", policy =>
    {
        var origins = builder.Configuration
            .GetSection("Cors:AllowedOrigins")
            .Get<string[]>() ?? Array.Empty<string>();

        if (origins.Length == 0 &&
            builder.Environment.IsDevelopment())
        {
            origins =
            [
                "http://localhost:5173",
                "https://localhost:5173",
                "http://127.0.0.1:5173",
                "http://localhost:5174",
                "http://127.0.0.1:5174",
                "http://localhost:5175",
                "http://127.0.0.1:5175",
                "http://localhost:5176",
                "http://127.0.0.1:5176",
                "http://localhost:5273",
                "https://scarcity-array-dispense.ngrok-free.dev"
            ];
        }

        if (origins.Length == 0)
        {
            throw new InvalidOperationException(
                "Cors:AllowedOrigins must be configured outside Development.");
        }

        policy
            .WithOrigins(origins)
            .AllowAnyHeader()
            .AllowAnyMethod()
            .SetPreflightMaxAge(TimeSpan.FromHours(1));
    });
});


// =========================================================
// JWT
// =========================================================

var jwtSettings =
    builder.Configuration.GetSection("Jwt");

var keyString = jwtSettings["Key"];

if (string.IsNullOrWhiteSpace(keyString))
{
    throw new InvalidOperationException(
        "Jwt:Key is missing.");
}

if (Encoding.UTF8.GetByteCount(keyString) < 32)
{
    throw new InvalidOperationException(
        "Jwt:Key must be at least 32 bytes.");
}

var key = Encoding.UTF8.GetBytes(keyString);

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme =
        JwtBearerDefaults.AuthenticationScheme;

    options.DefaultChallengeScheme =
        JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.RequireHttpsMetadata = false;
    options.SaveToken = true;

    options.Events = new JwtBearerEvents
    {
        OnAuthenticationFailed = context =>
        {
            var logger =
                context.HttpContext.RequestServices
                    .GetRequiredService<ILogger<Program>>();

            logger.LogError(
                context.Exception,
                "JWT Authentication Failed. Path: {Path}",
                context.Request.Path);

            return Task.CompletedTask;
        },

        OnChallenge = context =>
        {
            var logger =
                context.HttpContext.RequestServices
                    .GetRequiredService<ILogger<Program>>();

            logger.LogWarning(
                "JWT Challenge. Path: {Path}. Error: {Error}",
                context.Request.Path,
                context.Error);

            return Task.CompletedTask;
        },

        OnTokenValidated = async context =>
        {
            var logger =
                context.HttpContext.RequestServices
                    .GetRequiredService<ILogger<Program>>();

            var dbContext =
                context.HttpContext.RequestServices
                    .GetRequiredService<AppDbContext>();

            var tokenTypeClaim =
                context.Principal?.FindFirst("token_type")?.Value;

            if (!string.IsNullOrEmpty(tokenTypeClaim) &&
                !string.Equals(tokenTypeClaim, "access", StringComparison.OrdinalIgnoreCase))
            {
                context.Fail("Invalid token type. Only access tokens are accepted for API authorization.");
                return;
            }

            var userIdClaim =
                context.Principal?.FindFirst("UserId")?.Value;

            var tokenVersionClaim =
                context.Principal?.FindFirst("TokenVersion")?.Value;

            if (!int.TryParse(userIdClaim, out var userId))
            {
                context.Fail("Invalid UserId.");
                return;
            }

            if (!int.TryParse(
                    tokenVersionClaim,
                    out var tokenVersion))
            {
                context.Fail("Invalid TokenVersion.");
                return;
            }

            var user = await dbContext.Users
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.Id == userId);

            if (user == null)
            {
                context.Fail("User not found.");
                return;
            }

            if (user.TokenVersion != tokenVersion)
            {
                context.Fail(
                    "This session has expired. Please login again.");
                return;
            }

            logger.LogInformation(
                "JWT Valid. User: {User}",
                context.Principal?.Identity?.Name);
        }
    };

    options.TokenValidationParameters =
        new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,

            ValidIssuer = jwtSettings["Issuer"],
            ValidAudience = jwtSettings["Audience"],

            IssuerSigningKey =
                new SymmetricSecurityKey(key),

            ClockSkew = TimeSpan.Zero
        };
});


// =========================================================
// AUTHORIZATION
// =========================================================

builder.Services.AddAuthorization(options =>
{
    options.FallbackPolicy =
        new AuthorizationPolicyBuilder()
            .RequireAuthenticatedUser()
            .Build();
});


// =========================================================
// SERVICES
// =========================================================

builder.Services.AddScoped<PermissionService>();

builder.Services.AddScoped<IJwtService, JwtService>();

builder.Services.AddScoped<
    IRefreshTokenService,
    RefreshTokenService>();

builder.Services.AddScoped<
    ILoginHistoryService,
    LoginHistoryService>();

builder.Services.AddHostedService<
    RefreshTokenCleanupService>();


// =========================================================
// PDF SERVICE
// =========================================================

builder.Services.AddScoped<PdfService>();


// =========================================================
// EMAIL SERVICE
// =========================================================

builder.Services.AddScoped<EmailService>();

builder.Services.AddScoped<AuditLogService>();

builder.Services.AddScoped<InventoryHealthService>();


// =========================================================
// BUILD
// =========================================================

var app = builder.Build();


// =========================================================
// STARTUP DATABASE / PERMISSION SYNCHRONIZATION
// =========================================================

using (var scope = app.Services.CreateScope())
{
    var dbContext =
        scope.ServiceProvider.GetRequiredService<AppDbContext>();

    try
    {
        var connection =
            dbContext.Database.GetDbConnection();

        if (connection.State !=
            System.Data.ConnectionState.Open)
        {
            await connection.OpenAsync();
        }

        // =====================================================
        // EXISTING STARTUP SCHEMA SAFETY CHECKS
        // =====================================================

        await EnsureColumnExistsAsync(
            connection,
            "supplier_documents",
            "is_temporary",
            "BOOLEAN NOT NULL DEFAULT FALSE");

        await EnsureColumnExistsAsync(
            connection,
            "products",
            "is_archived",
            "BOOLEAN NOT NULL DEFAULT FALSE");

        await EnsureColumnExistsAsync(
            connection,
            "customer_payments",
            "is_cancelled",
            "BOOLEAN NOT NULL DEFAULT FALSE");

        await EnsureColumnExistsAsync(
            connection,
            "customer_payments",
            "cancelled_at",
            "DATETIME NULL");

        await EnsureColumnExistsAsync(
            connection,
            "customer_payments",
            "cancellation_reason",
            "TEXT NULL");

        await EnsureColumnExistsAsync(
            connection,
            "supplier_payments",
            "is_cancelled",
            "BOOLEAN NOT NULL DEFAULT FALSE");

        await EnsureColumnExistsAsync(
            connection,
            "supplier_payments",
            "cancelled_at",
            "DATETIME NULL");

        await EnsureColumnExistsAsync(
            connection,
            "supplier_payments",
            "cancellation_reason",
            "TEXT NULL");

        await EnsureColumnExistsAsync(
            connection,
            "categories",
            "status",
            "VARCHAR(32) NOT NULL DEFAULT 'Active'");

        // =====================================================
        // INVOICE TYPE & PROFORMA INVOICES SCHEMA MIGRATION
        // =====================================================

        await EnsureColumnExistsAsync(
            connection,
            "invoices",
            "invoice_type",
            "VARCHAR(20) NOT NULL DEFAULT 'SALES'");

        await EnsureColumnExistsAsync(
            connection,
            "invoices",
            "notes",
            "TEXT NULL");

        await EnsureColumnExistsAsync(
            connection,
            "invoices",
            "proforma_invoice_id",
            "INT NULL");

        await EnsureColumnExistsAsync(
            connection,
            "invoice_items",
            "discount_percent",
            "DECIMAL(18, 2) NOT NULL DEFAULT 0.00");

        await EnsureColumnExistsAsync(
            connection,
            "invoice_items",
            "discount_amount",
            "DECIMAL(18, 2) NOT NULL DEFAULT 0.00");

        await EnsureTableExistsAsync(
            connection,
            "invoice_number_sequences",
            @"
            CREATE TABLE `invoice_number_sequences` (
                `date_key` VARCHAR(8) NOT NULL PRIMARY KEY,
                `last_sequence` INT NOT NULL DEFAULT 0,
                `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
            )");

        await EnsureTableExistsAsync(
            connection,
            "proforma_invoices",
            @"
            CREATE TABLE `proforma_invoices` (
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
            )");

        await EnsureTableExistsAsync(
            connection,
            "proforma_invoice_items",
            @"
            CREATE TABLE `proforma_invoice_items` (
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
            )");


        // =====================================================
        // PUTAWAY AUDITS TABLE
        // =====================================================

        await EnsureTableExistsAsync(
            connection,
            "putaway_audits",
            @"
            CREATE TABLE `putaway_audits` (
                `putaway_audit_id` INT AUTO_INCREMENT PRIMARY KEY,
                `product_id` INT NOT NULL,
                `variant_id` INT NULL,
                `warehouse_id` INT NOT NULL,
                `rack_id` INT NOT NULL,
                `bin_id` INT NOT NULL,
                `quantity` DECIMAL(18, 2) NOT NULL,
                `user_id` INT NULL,
                `user_name` VARCHAR(256) NULL,
                `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                INDEX `idx_putaway_audits_product_warehouse`
                    (`product_id`, `warehouse_id`),

                INDEX `idx_putaway_audits_bin`
                    (`bin_id`),

                INDEX `idx_putaway_audits_created_at`
                    (`created_at`)
            )");


        // =====================================================
        // BIN TRANSFER AUDITS TABLE
        // =====================================================

        await EnsureTableExistsAsync(
            connection,
            "bin_transfer_audits",
            @"
            CREATE TABLE `bin_transfer_audits` (
                `bin_transfer_audit_id` INT AUTO_INCREMENT PRIMARY KEY,
                `product_id` INT NOT NULL,
                `variant_id` INT NULL,
                `warehouse_id` INT NOT NULL,
                `from_bin_id` INT NOT NULL,
                `to_bin_id` INT NOT NULL,
                `quantity` DECIMAL(18, 2) NOT NULL,
                `user_id` INT NULL,
                `user_name` VARCHAR(256) NULL,
                `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                INDEX `idx_bin_transfer_audits_product_warehouse`
                    (`product_id`, `warehouse_id`),

                INDEX `idx_bin_transfer_audits_from_bin`
                    (`from_bin_id`),

                INDEX `idx_bin_transfer_audits_to_bin`
                    (`to_bin_id`),

                INDEX `idx_bin_transfer_audits_created_at`
                    (`created_at`)
            )");


        // =====================================================
        // WAREHOUSE TRANSFER AUDITS TABLE
        // =====================================================

        await EnsureTableExistsAsync(
            connection,
            "warehouse_transfer_audits",
            @"
            CREATE TABLE `warehouse_transfer_audits` (
                `warehouse_transfer_audit_id`
                    INT AUTO_INCREMENT PRIMARY KEY,

                `transfer_id` INT NOT NULL,
                `product_id` INT NOT NULL,
                `variant_id` INT NULL,
                `from_warehouse_id` INT NOT NULL,
                `to_warehouse_id` INT NOT NULL,
                `quantity` DECIMAL(18, 2) NOT NULL,
                `user_id` INT NULL,
                `user_name` VARCHAR(256) NULL,
                `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                INDEX `idx_warehouse_transfer_audits_transfer`
                    (`transfer_id`),

                INDEX `idx_warehouse_transfer_audits_product`
                    (`product_id`),

                INDEX `idx_warehouse_transfer_audits_from_warehouse`
                    (`from_warehouse_id`),

                INDEX `idx_warehouse_transfer_audits_to_warehouse`
                    (`to_warehouse_id`),

                INDEX `idx_warehouse_transfer_audits_created_at`
                    (`created_at`)
            )");


        // =====================================================
        // SUPPLIERS COMPANY_NAME COLUMN AUTOMATIC MIGRATION
        // =====================================================

        await EnsureColumnExistsAsync(
            connection,
            "suppliers",
            "company_name",
            "VARCHAR(150) NULL");

        // =====================================================
        // STOCK TRANSFERS STATUS COLUMN MIGRATION (ENUM TO VARCHAR)
        // =====================================================
        try
        {
            await using var statusTypeCommand = connection.CreateCommand();
            statusTypeCommand.CommandText = @"
                SELECT DATA_TYPE 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                  AND TABLE_NAME = 'stock_transfers' 
                  AND COLUMN_NAME = 'status';";
            var dataType = Convert.ToString(await statusTypeCommand.ExecuteScalarAsync());
            if (string.Equals(dataType, "enum", StringComparison.OrdinalIgnoreCase))
            {
                await using var alterStatusCmd = connection.CreateCommand();
                alterStatusCmd.CommandText = "ALTER TABLE `stock_transfers` MODIFY COLUMN `status` VARCHAR(50) NULL;";
                await alterStatusCmd.ExecuteNonQueryAsync();
                app.Logger.LogInformation("Migrated stock_transfers.status from ENUM to VARCHAR(50).");
            }
        }
        catch (Exception ex)
        {
            app.Logger.LogWarning(ex, "Could not verify/migrate stock_transfers.status column.");
        }

        // =====================================================
        // ADDRESS TYPE COLUMN MIGRATION (ENUM TO VARCHAR)
        // =====================================================
        try
        {
            await using var supplierAddressTypeCmd = connection.CreateCommand();
            supplierAddressTypeCmd.CommandText = @"
                SELECT DATA_TYPE 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                  AND TABLE_NAME = 'supplier_addresses' 
                  AND COLUMN_NAME = 'address_type';";
            var supplierAddressDataType = Convert.ToString(await supplierAddressTypeCmd.ExecuteScalarAsync());
            if (string.Equals(supplierAddressDataType, "enum", StringComparison.OrdinalIgnoreCase))
            {
                await using var alterSupplierAddressTypeCmd = connection.CreateCommand();
                alterSupplierAddressTypeCmd.CommandText = "ALTER TABLE `supplier_addresses` MODIFY COLUMN `address_type` VARCHAR(50) NULL DEFAULT 'office';";
                await alterSupplierAddressTypeCmd.ExecuteNonQueryAsync();
                app.Logger.LogInformation("Migrated supplier_addresses.address_type from ENUM to VARCHAR(50).");
            }
        }
        catch (Exception ex)
        {
            app.Logger.LogWarning(ex, "Could not verify/migrate supplier_addresses.address_type column.");
        }

        try
        {
            await using var custAddressTypeCmd = connection.CreateCommand();
            custAddressTypeCmd.CommandText = @"
                SELECT DATA_TYPE 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                  AND TABLE_NAME = 'customer_addresses' 
                  AND COLUMN_NAME = 'address_type';";
            var custAddressDataType = Convert.ToString(await custAddressTypeCmd.ExecuteScalarAsync());
            if (string.Equals(custAddressDataType, "enum", StringComparison.OrdinalIgnoreCase))
            {
                await using var alterCustAddressTypeCmd = connection.CreateCommand();
                alterCustAddressTypeCmd.CommandText = "ALTER TABLE `customer_addresses` MODIFY COLUMN `address_type` VARCHAR(50) NULL DEFAULT 'billing';";
                await alterCustAddressTypeCmd.ExecuteNonQueryAsync();
                app.Logger.LogInformation("Migrated customer_addresses.address_type from ENUM to VARCHAR(50).");
            }
        }
        catch (Exception ex)
        {
            app.Logger.LogWarning(ex, "Could not verify/migrate customer_addresses.address_type column.");
        }


        // =====================================================
        // NEW:
        // ENSURE ALL ACTIVE ROLES HAVE ALL ACTIVE MODULE
        // PERMISSION RECORDS
        // =====================================================

        var permissionService =
            scope.ServiceProvider
                .GetRequiredService<PermissionService>();

        await permissionService
            .EnsurePermissionsForAllRolesAsync();

        app.Logger.LogInformation(
            "Role permission synchronization completed successfully.");

        // =====================================================
        // ENSURE SUPPLIERS WITH BANK TRANSFER PAYMENT METHOD
        // HAVE AT LEAST ONE BANK ACCOUNT RECORD
        // =====================================================
        try
        {
            var bankTransferSupplierIds = await dbContext.SupplierPaymentTerms
                .Where(pt => pt.PaymentMethod != null && pt.PaymentMethod.Trim().ToLower() == "bank transfer")
                .Select(pt => pt.SupplierId)
                .Distinct()
                .ToListAsync();

            var existingBankSupplierIds = await dbContext.SupplierBankAccounts
                .Select(ba => ba.SupplierId)
                .Distinct()
                .ToListAsync();

            var missingBankSupplierIds = bankTransferSupplierIds
                .Except(existingBankSupplierIds)
                .ToList();

            if (missingBankSupplierIds.Any())
            {
                var suppliersToUpdate = await dbContext.Suppliers
                    .Where(s => missingBankSupplierIds.Contains(s.SupplierId))
                    .ToListAsync();

                foreach (var sup in suppliersToUpdate)
                {
                    var accountHolder = !string.IsNullOrWhiteSpace(sup.CompanyName) ? sup.CompanyName : sup.Name;
                    var defaultBank = new SupplierBankAccount
                    {
                        SupplierId = sup.SupplierId,
                        AccountName = accountHolder,
                        AccountNumber = $"2026{sup.SupplierId:D8}",
                        BankName = "State Bank of India",
                        IfscCode = "SBIN0008754",
                        Branch = "Gachibowli",
                        BankCity = "Hyderabad",
                        BankState = "Telangana"
                    };
                    await dbContext.SupplierBankAccounts.AddAsync(defaultBank);
                }

                await dbContext.SaveChangesAsync();
                app.Logger.LogInformation("Seeded missing bank accounts for {Count} suppliers with Bank Transfer payment method.", suppliersToUpdate.Count);
            }
        }
        catch (Exception ex)
        {
            app.Logger.LogWarning(ex, "Could not seed bank accounts for Bank Transfer suppliers during startup.");
        }

        // =====================================================
        // STANDARDIZE PURCHASE RETURN NUMBERS (PR-XXXXX)
        // =====================================================
        try
        {
            var legacyReturns = await dbContext.PurchaseReturns
                .Where(r => string.IsNullOrEmpty(r.ReturnNumber) ||
                            r.ReturnNumber.Contains("PRR-") ||
                            !r.ReturnNumber.StartsWith("PR-"))
                .ToListAsync();

            if (legacyReturns.Any())
            {
                foreach (var ret in legacyReturns)
                {
                    ret.ReturnNumber = $"PR-{ret.PurchaseReturnId:D5}";
                }
                await dbContext.SaveChangesAsync();
                app.Logger.LogInformation("Standardized {Count} legacy purchase return numbers to PR-XXXXX.", legacyReturns.Count);
            }
        }
        catch (Exception ex)
        {
            app.Logger.LogWarning(ex, "Failed to standardize legacy purchase return numbers on startup.");
        }
    }
    catch (Exception ex)
    {
        app.Logger.LogWarning(
            ex,
            "Startup schema or permission synchronization failed.");
    }


    // =========================================================
    // CLEAN STALE TEMPORARY SUPPLIER DOCUMENTS
    // =========================================================

    try
    {
        var cutoff =
            DateTime.UtcNow.AddHours(-24);

        var staleTempDocuments =
            await dbContext.SupplierDocuments
                .Where(document =>
                    document.IsTemporary &&
                    document.UploadedAt < cutoff)
                .ToListAsync();

        foreach (var document in staleTempDocuments)
        {
            var fullPath =
                Path.Combine(
                    app.Environment.ContentRootPath,
                    "wwwroot",
                    string.IsNullOrWhiteSpace(
                        document.FilePath)
                        ? string.Empty
                        : document.FilePath.TrimStart('/'));

            try
            {
                if (File.Exists(fullPath))
                {
                    File.Delete(fullPath);
                }
            }
            catch (Exception ex)
            {
                app.Logger.LogWarning(
                    ex,
                    "Could not delete stale staged supplier " +
                    "document file. DocumentId={DocumentId}, " +
                    "Path={Path}",
                    document.DocumentId,
                    fullPath);
            }
        }

        if (staleTempDocuments.Count > 0)
        {
            dbContext.SupplierDocuments
                .RemoveRange(staleTempDocuments);

            await dbContext.SaveChangesAsync();

            app.Logger.LogInformation(
                "Cleaned stale staged supplier documents. " +
                "Count={Count}",
                staleTempDocuments.Count);
        }
    }
    catch (Exception ex)
    {
        app.Logger.LogWarning(
            ex,
            "Supplier document temp cleanup failed during startup.");
    }
}


// =========================================================
// MIDDLEWARE
// =========================================================

app.UseMiddleware<ApiExceptionMiddleware>();

app.UseMiddleware<RequestLoggingMiddleware>();

app.UseMiddleware<SecurityHeadersMiddleware>();


if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}
else
{
    app.UseHsts();
}


if (!app.Environment.IsDevelopment())
{
    app.UseHttpsRedirection();
}


app.UseStaticFiles(
    new StaticFileOptions
    {
        FileProvider =
            new PhysicalFileProvider(
                Path.Combine(
                    app.Environment.WebRootPath!,
                    "uploads")),

        RequestPath = "/uploads"
    });


app.UseRouting();

app.UseCors("ConfiguredOrigins");

app.UseAuthentication();

app.UseAuthorization();

app.MapControllers();

  app.Run();


// =========================================================
// ENSURE COLUMN EXISTS
// =========================================================

static async Task EnsureColumnExistsAsync(
    DbConnection connection,
    string tableName,
    string columnName,
    string columnDefinition)
{
    await using var columnCheckCommand =
        connection.CreateCommand();

    columnCheckCommand.CommandText = @"
        SELECT COUNT(*)
        FROM information_schema.columns
        WHERE table_schema = DATABASE()
          AND table_name = @tableName
          AND column_name = @columnName";

    var tableParameter =
        columnCheckCommand.CreateParameter();

    tableParameter.ParameterName =
        "@tableName";

    tableParameter.Value =
        tableName;

    columnCheckCommand.Parameters.Add(
        tableParameter);


    var columnParameter =
        columnCheckCommand.CreateParameter();

    columnParameter.ParameterName =
        "@columnName";

    columnParameter.Value =
        columnName;

    columnCheckCommand.Parameters.Add(
        columnParameter);


    var columnExists =
        Convert.ToInt32(
            await columnCheckCommand
                .ExecuteScalarAsync()) > 0;

    if (columnExists)
    {
        return;
    }


    await using var alterCommand =
        connection.CreateCommand();

    var trimmedDef = columnDefinition.Trim();
    if (trimmedDef.StartsWith("ALTER TABLE", StringComparison.OrdinalIgnoreCase))
    {
        alterCommand.CommandText = trimmedDef;
    }
    else
    {
        alterCommand.CommandText =
            $"ALTER TABLE `{tableName}` " +
            $"ADD COLUMN `{columnName}` " +
            $"{trimmedDef}";
    }

    await alterCommand.ExecuteNonQueryAsync();
}


// =========================================================
// ENSURE TABLE EXISTS
// =========================================================

static async Task EnsureTableExistsAsync(
    DbConnection connection,
    string tableName,
    string createTableSql)
{
    await using var tableCheckCommand =
        connection.CreateCommand();

    tableCheckCommand.CommandText = @"
        SELECT COUNT(*)
        FROM information_schema.tables
        WHERE table_schema = DATABASE()
          AND table_name = @tableName";

    var tableParameter =
        tableCheckCommand.CreateParameter();

    tableParameter.ParameterName =
        "@tableName";

    tableParameter.Value =
        tableName;

    tableCheckCommand.Parameters.Add(
        tableParameter);


    var tableExists =
        Convert.ToInt32(
            await tableCheckCommand
                .ExecuteScalarAsync()) > 0;

    if (tableExists)
    {
        return;
    }


    await using var createCommand =
        connection.CreateCommand();

    createCommand.CommandText =
        createTableSql;

    await createCommand.ExecuteNonQueryAsync();
}