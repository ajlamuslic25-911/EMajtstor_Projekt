using EMajstorAPI.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Text.Json;

[Route("api/[controller]")]
[ApiController]
public class RezervacijeController : ControllerBase
{
    private readonly EMajstorDbContext _context;

    public RezervacijeController(EMajstorDbContext context)
    {
        _context = context;
    }

    // GET: api/Rezervacije/majstor/{majstorId} 
    
    [HttpGet("majstor/{majstorId}")]
    public async Task<ActionResult<IEnumerable<Rezervacija>>> GetRezervacijeZaMajstora(int majstorId)
    {
        return await _context.Rezervacije
            .Include(r => r.Korisnik) 
            .Include(r => r.Majstor)  
            .Where(r => r.MajstorId == majstorId)
            .ToListAsync();
    }

    // GET: api/Rezervacije/korisnik/{korisnikId}
    
    [HttpGet("korisnik/{korisnikId}")]
    public async Task<ActionResult<IEnumerable<Rezervacija>>> GetRezervacijeZaKorisnika(int korisnikId)
    {
        return await _context.Rezervacije
            .Include(r => r.Majstor)  
            .Include(r => r.Korisnik) 
            .Where(r => r.KorisnikId == korisnikId)
            .ToListAsync();
    }

    [HttpGet("zauzeti-termini/{majstorId}")]
    public async Task<ActionResult<IEnumerable<DateTime>>> GetZauzetiTermini(int majstorId)
    {
        return await _context.Rezervacije
            .Where(r => r.MajstorId == majstorId && r.Status == "Odobreno")
            .Select(r => r.Termin)
            .ToListAsync();
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> PutRezervacija(int id, [FromBody] JsonElement body)
    {
        
        var rezervacija = await _context.Rezervacije.FindAsync(id);
        if (rezervacija == null) return NotFound();

        
        if (body.TryGetProperty("status", out JsonElement statusElement))
        {
            rezervacija.Status = statusElement.GetString();
        }
        else
        {
            return BadRequest("Polje 'status' nije pronađeno.");
        }

        _context.Entry(rezervacija).State = EntityState.Modified;

        try
        {
            await _context.SaveChangesAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            return NotFound();
        }

        return NoContent(); 
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<Rezervacija>>> GetRezervacije()
    {
        
        return await _context.Rezervacije
            .Include(r => r.Korisnik)
            .Include(r => r.Majstor)
            .ToListAsync();
    }

    [HttpPost]
    public async Task<ActionResult<Rezervacija>> PostRezervacija(Rezervacija rezervacija)
    {
        _context.Rezervacije.Add(rezervacija);
        await _context.SaveChangesAsync();
        return Ok(rezervacija);
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteRezervacija(int id)
    {
        var rez = await _context.Rezervacije.FindAsync(id);
        if (rez == null) return NotFound();

        _context.Rezervacije.Remove(rez);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}