using IMSBackend.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class DamageInventoryController : ControllerBase
    {
        private readonly AppDbContext _context;

        public DamageInventoryController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> GetDamageInventory()
        {
            try
            {
                var stocks = await _context.Stocks.ToListAsync();
                var products = await _context.Products.ToListAsync();
                var warehouses = await _context.Warehouses.ToListAsync();
                var damages = await _context.Damages.ToListAsync();

                var data = stocks
                    .GroupBy(x => new { x.ProductId, x.WarehouseId })
                    .Select(g =>
                    {
                        var product = products.FirstOrDefault(p => p.ProductId == g.Key.ProductId);
                        var warehouse = warehouses.FirstOrDefault(w => w.WarehouseId == g.Key.WarehouseId);

                        var availableStock = g.Sum(x => x.AvailableQuantity);
                        var costPrice = product?.CostPrice ?? 0;

                        var productDamages = damages
                            .Where(d => d.ProductId == g.Key.ProductId)
                            .ToList();

                        var damageStock = productDamages
                            .Where(d => d.ActionTaken == "Move To Damage Stock")
                            .Sum(d => d.DamageQuantity);

                        var repairStock = productDamages
                            .Where(d => d.ActionTaken == "Repair")
                            .Sum(d => d.DamageQuantity);

                        var scrapStock = productDamages
                            .Where(d =>
                                d.ActionTaken == "Scrap" ||
                                d.ActionTaken == "Return To Stock" ||
                                d.ActionTaken == "Returned To Stock")
                            .Sum(d => d.DamageQuantity);

                        return new
                        {
                            product = product?.Name ?? "",
                            sku = product?.SKU ?? "",
                            warehouse = warehouse?.Name ?? "",
                            availableStock,
                            damageStock,
                            repairStock,
                            scrapStock,
                            stockValue = availableStock * costPrice
                        };
                    })
                    .OrderBy(x => x.product)
                    .ToList();

                return Ok(data);
            }
            catch (Exception ex)
            {
                return BadRequest(new
                {
                    error = ex.Message,
                    inner = ex.InnerException?.Message
                });
            }
        }
    }
}