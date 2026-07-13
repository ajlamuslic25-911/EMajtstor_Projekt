using Microsoft.AspNetCore.Mvc;
using EMajstorAPI.Data;
using Microsoft.EntityFrameworkCore;

[Route("api/[controller]")]
[ApiController]
public class MajstoriController : ControllerBase
{
    private readonly EMajstorDbContext _context;

    public MajstoriController(EMajstorDbContext context)
    {
        _context = context;
    }

    // GET: api/Majstori
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Majstor>>> GetMajstori(string? filter)
    {
        
        if (string.IsNullOrWhiteSpace(filter))
        {
            return await _context.Majstori.ToListAsync();
        }

        
        return await _context.Majstori
            .Where(m => m.Ime.Contains(filter) ||
                        m.Prezime.Contains(filter) ||
                        m.Usluga.Contains(filter))
            .ToListAsync();
    }
    // GET: api/Majstori/pretraga?pojam=nekoIme
    [HttpGet("pretraga")]
    public async Task<ActionResult<IEnumerable<Majstor>>> Pretrazi(string pojam)
    {
        
        if (string.IsNullOrWhiteSpace(pojam))
        {
            return await _context.Majstori.ToListAsync();
        }

        
        return await _context.Majstori
            .Where(m => m.Ime.Contains(pojam) ||
                        m.Prezime.Contains(pojam) ||
                        m.Usluga.Contains(pojam))
            .ToListAsync();
    }

    [HttpPost]
    public async Task<ActionResult<Majstor>> PostMajstor(Majstor majstor)
    {
        
        bool postoji = await _context.Majstori.AnyAsync(m => m.Email == majstor.Email);
        if (postoji)
        {
            return BadRequest("Majstor sa ovim emailom već postoji.");
        }

        _context.Majstori.Add(majstor);
        await _context.SaveChangesAsync();

        
        return Ok(majstor);
    }

    // DELETE: api/Majstori/5
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteMajstor(int id)
    {
        var majstor = await _context.Majstori.FindAsync(id);
        if (majstor == null)
        {
            return NotFound("Majstor nije pronađen.");
        }

        _context.Majstori.Remove(majstor);
        await _context.SaveChangesAsync();

        return NoContent(); 
    }

    // PUT: api/Majstori/5
    [HttpPut("{id}")]
    public async Task<IActionResult> PutMajstor(int id, Majstor majstor)
    {
        if (id != majstor.Id)
        {
            return BadRequest("ID-jevi se ne podudaraju.");
        }

        _context.Entry(majstor).State = EntityState.Modified;

        try
        {
            await _context.SaveChangesAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            return NotFound("Majstor nije pronađen.");
        }

        return NoContent();
    }
    // GET: api/Majstori/5
    [HttpGet("{id}")]
    public async Task<ActionResult<Majstor>> GetMajstorProfil(int id)
    {
        var majstor = await _context.Majstori
            .Include(m => m.Recenzije) 
            .Include(m => m.Termini)   
            .FirstOrDefaultAsync(m => m.Id == id);

        if (majstor == null)
        {
            return NotFound("Majstor nije pronađen.");
        }

        return majstor;
    }
}