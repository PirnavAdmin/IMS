using System.Security.Claims;
using IMSBackend.Contracts;
using IMSBackend.Data;
using IMSBackend.DTOs;
using IMSBackend.Models;
using IMSBackend.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class PurchaseReturnShipmentsController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly AuditLogService _auditLogService;
        private readonly ILogger<PurchaseReturnShipmentsController> _logger;

        public PurchaseReturnShipmentsController(AppDbContext context, AuditLogService auditLogService,
            ILogger<PurchaseReturnShipmentsController> logger)
        { _context = context; _auditLogService = auditLogService; _logger = logger; }

        [HttpGet]
        public async Task<IActionResult> GetShipments(CancellationToken cancellationToken = default)
        {
            var query =
                from sh in _context.PurchaseReturnShipments.AsNoTracking()
                join ret in _context.PurchaseReturns.AsNoTracking() on sh.ReturnId equals ret.ReturnId into rg
                from purchaseReturn in rg.DefaultIfEmpty()
                join sup in _context.Suppliers.AsNoTracking() on sh.SupplierId equals sup.SupplierId into sg
                from supplier in sg.DefaultIfEmpty()
                join wh in _context.Warehouses.AsNoTracking() on sh.WarehouseId equals wh.WarehouseId into wg
                from warehouse in wg.DefaultIfEmpty()
                select new PurchaseReturnShipmentListDto
                {
                    ShipmentId = sh.ShipmentId,
                    ShipmentNumber = sh.ShipmentNumber,
                    ReturnId = sh.ReturnId,
                    ReturnNumber = purchaseReturn != null ? purchaseReturn.ReturnNumber : null,
                    SupplierId = sh.SupplierId,
                    SupplierName = supplier != null ? supplier.Name : null,
                    WarehouseId = sh.WarehouseId,
                    WarehouseName = warehouse != null ? warehouse.Name : null,
                    CarrierName = sh.CarrierName,
                    TrackingNumber = sh.TrackingNumber,
                    ShipmentDate = sh.ShipmentDate,
                    ExpectedDeliveryDate = sh.ExpectedDeliveryDate,
                    DeliveredDate = sh.DeliveredDate,
                    Status = sh.Status,
                    Packages = sh.Packages,
                    Qty = sh.Qty,
                    Freight = sh.Freight
                };

            var result = await query.OrderByDescending(s => s.ShipmentDate).ToListAsync(cancellationToken);
            return Ok(ApiResponse<object>.Ok(result, $"{result.Count} record(s) found."));
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetShipment(int id, CancellationToken cancellationToken = default)
        {
            var sh = await _context.PurchaseReturnShipments.AsNoTracking()
                .FirstOrDefaultAsync(s => s.ShipmentId == id, cancellationToken);
            if (sh == null) return NotFound(ApiResponse<object>.Fail("Shipment not found.", traceId: HttpContext.TraceIdentifier));

            var ret = await _context.PurchaseReturns.AsNoTracking().FirstOrDefaultAsync(r => r.ReturnId == sh.ReturnId, cancellationToken);
            var supplier = sh.SupplierId.HasValue ? await _context.Suppliers.AsNoTracking().FirstOrDefaultAsync(s => s.SupplierId == sh.SupplierId, cancellationToken) : null;
            var warehouse = sh.WarehouseId.HasValue ? await _context.Warehouses.AsNoTracking().FirstOrDefaultAsync(w => w.WarehouseId == sh.WarehouseId, cancellationToken) : null;

            return Ok(ApiResponse<object>.Ok(new PurchaseReturnShipmentDetailDto
            {
                ShipmentId = sh.ShipmentId,
                ShipmentNumber = sh.ShipmentNumber,
                ReturnId = sh.ReturnId,
                ReturnNumber = ret?.ReturnNumber,
                SupplierId = sh.SupplierId,
                SupplierName = supplier?.Name,
                WarehouseId = sh.WarehouseId,
                WarehouseName = warehouse?.Name,
                CarrierName = sh.CarrierName,
                TrackingNumber = sh.TrackingNumber,
                ShipmentDate = sh.ShipmentDate,
                ExpectedDeliveryDate = sh.ExpectedDeliveryDate,
                DeliveredDate = sh.DeliveredDate,
                Status = sh.Status,
                Notes = sh.Notes,
                Packages = sh.Packages,
                Qty = sh.Qty,
                Freight = sh.Freight,
                CreatedBy = sh.CreatedBy,
                CreatedAt = sh.CreatedAt,
                UpdatedAt = sh.UpdatedAt
            }));
        }



        // GET: api/PurchaseReturnShipments/purchase-returns
        [HttpGet("purchase-returns")]
        public async Task<IActionResult> GetPurchaseReturnsForShipment(
            CancellationToken cancellationToken = default)
        {
            var returns = await (
                from pr in _context.PurchaseReturns.AsNoTracking()
                join s in _context.Suppliers.AsNoTracking()
                    on pr.SupplierId equals s.SupplierId
                join w in _context.Warehouses.AsNoTracking()
                    on pr.WarehouseId equals w.WarehouseId
                join pri in _context.PurchaseReturnItems.AsNoTracking()
                    on pr.ReturnId equals pri.ReturnId
                where !pr.IsDeleted
                select new
                {
                    returnId = pr.ReturnId,
                    returnNumber = pr.ReturnNumber,

                    supplierId = s.SupplierId,
                    supplierName = s.Name,

                    warehouseId = w.WarehouseId,
                    warehouseName = w.Name,

                    quantity = pri.ReturnQty
                })
                .ToListAsync(cancellationToken);

            return Ok(ApiResponse<object>.Ok(
                returns,
                $"{returns.Count} purchase return(s) found."));
        }




        [HttpPost]
        public async Task<IActionResult> CreateShipment(
            [FromBody] CreatePurchaseReturnShipmentDto dto, CancellationToken cancellationToken = default)
        {
            var ret = await _context.PurchaseReturns.FirstOrDefaultAsync(r => r.ReturnId == dto.ReturnId && !r.IsDeleted, cancellationToken);
            if (ret == null) return BadRequest(ApiResponse<object>.Fail("Purchase return not found.", traceId: HttpContext.TraceIdentifier));

            var userName = User.FindFirstValue(ClaimTypes.Name) ?? "System";
            var lastCount = await _context.PurchaseReturnShipments.CountAsync(cancellationToken);
            var shipmentNumber = $"SHP-{(lastCount + 1):D5}";

            var shipment = new PurchaseReturnShipment
            {
                ShipmentNumber = shipmentNumber,
                ReturnId = dto.ReturnId,
                SupplierId = dto.SupplierId ?? ret.SupplierId,
                WarehouseId = dto.WarehouseId ?? ret.WarehouseId,
                CarrierName = dto.CarrierName,
                TrackingNumber = dto.TrackingNumber,
                ShipmentDate = dto.ShipmentDate,
                ExpectedDeliveryDate = dto.ExpectedDeliveryDate,
                Packages = dto.Packages,
                Qty = dto.Qty,
                Freight = dto.Freight,
                Status = "Pending",
                Notes = dto.Notes,
                CreatedBy = userName,
                CreatedAt = DateTime.UtcNow
            };

            _context.PurchaseReturnShipments.Add(shipment);
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("CREATE", "PurchaseReturnShipment", shipment.ShipmentId,
                $"Shipment {shipmentNumber} created for return {ret.ReturnNumber}.", "purchase_return_shipments", cancellationToken);

            return CreatedAtAction(nameof(GetShipment), new { id = shipment.ShipmentId },
                ApiResponse<object>.Ok(new { shipment.ShipmentId, shipment.ShipmentNumber, shipment.Status }, "Shipment created."));
        }

        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateShipment(
            int id, [FromBody] UpdatePurchaseReturnShipmentDto dto, CancellationToken cancellationToken = default)
        {
            var sh = await _context.PurchaseReturnShipments.FirstOrDefaultAsync(s => s.ShipmentId == id, cancellationToken);
            if (sh == null) return NotFound(ApiResponse<object>.Fail("Shipment not found.", traceId: HttpContext.TraceIdentifier));

            if (dto.CarrierName != null) sh.CarrierName = dto.CarrierName;
            if (dto.TrackingNumber != null) sh.TrackingNumber = dto.TrackingNumber;
            if (dto.ShipmentDate.HasValue) sh.ShipmentDate = dto.ShipmentDate;
            if (dto.ExpectedDeliveryDate.HasValue) sh.ExpectedDeliveryDate = dto.ExpectedDeliveryDate;
            if (dto.DeliveredDate.HasValue) sh.DeliveredDate = dto.DeliveredDate;
            if (!string.IsNullOrWhiteSpace(dto.Status)) sh.Status = dto.Status;
            if (dto.Packages.HasValue) sh.Packages = dto.Packages.Value;
            if (dto.Qty.HasValue) sh.Qty = dto.Qty.Value;
            if (dto.Freight.HasValue) sh.Freight = dto.Freight.Value;
            if (dto.Notes != null) sh.Notes = dto.Notes;
            sh.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("UPDATE", "PurchaseReturnShipment", id,
                $"Shipment {sh.ShipmentNumber} updated.", "purchase_return_shipments", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { sh.ShipmentId, sh.Status }, "Shipment updated."));
        }

        [HttpPatch("{id:int}/dispatch")]
        public async Task<IActionResult> Dispatch(int id, CancellationToken cancellationToken = default)
        {
            var sh = await _context.PurchaseReturnShipments.FirstOrDefaultAsync(s => s.ShipmentId == id, cancellationToken);
            if (sh == null) return NotFound(ApiResponse<object>.Fail("Shipment not found.", traceId: HttpContext.TraceIdentifier));

            sh.Status = "Dispatched"; sh.ShipmentDate = sh.ShipmentDate ?? DateTime.UtcNow; sh.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("STATUS_CHANGE", "PurchaseReturnShipment", id,
                $"Shipment {sh.ShipmentNumber} dispatched.", "purchase_return_shipments", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { sh.ShipmentId, sh.Status }, "Shipment marked as Dispatched."));
        }

        [HttpPatch("{id:int}/deliver")]
        public async Task<IActionResult> MarkDelivered(int id, CancellationToken cancellationToken = default)
        {
            var sh = await _context.PurchaseReturnShipments.FirstOrDefaultAsync(s => s.ShipmentId == id, cancellationToken);
            if (sh == null) return NotFound(ApiResponse<object>.Fail("Shipment not found.", traceId: HttpContext.TraceIdentifier));

            sh.Status = "Delivered"; sh.DeliveredDate = DateTime.UtcNow; sh.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync(cancellationToken);
            await _auditLogService.LogAsync("STATUS_CHANGE", "PurchaseReturnShipment", id,
                $"Shipment {sh.ShipmentNumber} marked as Delivered.", "purchase_return_shipments", cancellationToken);

            return Ok(ApiResponse<object>.Ok(new { sh.ShipmentId, sh.Status }, "Shipment marked as Delivered."));
        }
    }
}
