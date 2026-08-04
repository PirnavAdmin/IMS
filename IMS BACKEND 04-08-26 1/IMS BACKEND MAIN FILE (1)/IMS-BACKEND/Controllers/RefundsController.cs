using IMSBackend.Data;
using IMSBackend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IMSBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class RefundsController : ControllerBase
    {
        private readonly AppDbContext _context;

        public RefundsController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> GetRefunds()
        {
            try
            {
                var refunds = await _context.Refunds
                    .OrderByDescending(x => x.RefundDate)
                    .ToListAsync();

                return Ok(refunds);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Message = ex.Message,
                    InnerException = ex.InnerException?.Message
                });
            }
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetRefund(int id)
        {
            var refund = await _context.Refunds
                .FirstOrDefaultAsync(x => x.RefundId == id);

            if (refund == null)
                return NotFound("Refund not found.");

            return Ok(refund);
        }
        [HttpPost]
        public async Task<IActionResult> CreateRefund([FromBody] Refund refund)
        {
            try
            {
                refund.CreatedAt = DateTime.Now;
                refund.UpdatedAt = DateTime.Now;

                _context.Refunds.Add(refund);
                await _context.SaveChangesAsync();

                return Ok(refund);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Message = ex.Message,
                    InnerException = ex.InnerException?.Message
                });
            }
        }
    }
}
