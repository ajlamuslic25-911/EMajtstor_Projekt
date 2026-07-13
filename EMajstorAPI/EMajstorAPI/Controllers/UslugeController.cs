using Microsoft.AspNetCore.Mvc;
using EMajstorAPI.Data;
using Microsoft.EntityFrameworkCore;

[Route("api/[controller]")]
[ApiController]
public class UslugeController : ControllerBase
{
    private readonly EMajstorDbContext _context;

    public UslugeController(EMajstorDbContext context)
    {
        _context = context;
    }

    // GET: api/Usluge
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Usluga>>> GetUsluge()
    {
        return await _context.Usluge.ToListAsync();
    }

    [HttpPost]
    public async Task<ActionResult<Usluga>> PostUsluga(Usluga usluga)
    {
        _context.Usluge.Add(usluga);
        await _context.SaveChangesAsync();

        return CreatedAtAction("GetUsluge", new { id = usluga.Id }, usluga);
    }
}