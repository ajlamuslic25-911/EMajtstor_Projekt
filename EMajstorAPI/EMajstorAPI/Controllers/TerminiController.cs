using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using EMajstorAPI.Data; 

[Route("api/[controller]")]
[ApiController]
public class TerminiController : ControllerBase
{
    private readonly EMajstorDbContext _context;

    public TerminiController(EMajstorDbContext context)
    {
        _context = context;
    }

    [HttpPost]
    public async Task<ActionResult> PostTermin(Termin noviTermin)
    {
        _context.Termini.Add(noviTermin);
        await _context.SaveChangesAsync();

        return Ok(noviTermin);
    }

    [HttpGet("zauzeti/{majstorId}")]
    public async Task<ActionResult<IEnumerable<DateTime>>> GetZauzetiTermini(int majstorId)
    {
        return await _context.Termini
            .Where(t => t.MajstorId == majstorId)
            .Select(t => t.Datum)
            .ToListAsync();
    }
}