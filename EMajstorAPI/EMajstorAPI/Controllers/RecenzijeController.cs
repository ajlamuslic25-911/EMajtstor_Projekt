using EMajstorAPI.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace EMajstorAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [AllowAnonymous] 
    public class RecenzijeController : ControllerBase
    {
        private readonly EMajstorDbContext _context;

        public RecenzijeController(EMajstorDbContext context)
        {
            _context = context;
        }

        [HttpPost]
        public async Task<ActionResult<Recenzija>> PostRecenzija(Recenzija recenzija)
        {
            if (recenzija.MajstorId == 0 || recenzija.KorisnikId == 0)
                return BadRequest("MajstorId i KorisnikId su obavezni.");

            _context.Recenzije.Add(recenzija);
            await _context.SaveChangesAsync();

            return Ok(recenzija);
        }

        [HttpGet("Majstor/{majstorId}")]
        public async Task<ActionResult<IEnumerable<Recenzija>>> GetRecenzijeZaMajstora(int majstorId)
        {
            
            return await _context.Recenzije
                .Where(r => r.MajstorId == majstorId)
                .ToListAsync();
        }
    }
}