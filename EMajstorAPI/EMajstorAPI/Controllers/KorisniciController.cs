using EMajstorAPI.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

[Route("api/[controller]")]
[ApiController]
public class KorisniciController : ControllerBase
{
    private readonly EMajstorDbContext _context;

    public KorisniciController(EMajstorDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<Korisnik>>> GetKorisnici()
    {
        return await _context.Korisnici.ToListAsync();
    }

    [HttpPost("login")]
    public async Task<ActionResult<object>> Login([FromBody] LoginRequest request)
    {
        var korisnik = await _context.Korisnici.AsNoTracking()
            .FirstOrDefaultAsync(k => k.Email.Trim() == request.Email.Trim() && k.Password == request.Password);
        if (korisnik != null) return Ok(new { id = korisnik.Id, uloga = "Korisnik" });

        var majstor = await _context.Majstori.AsNoTracking()
            .FirstOrDefaultAsync(m => m.Email.Trim() == request.Email.Trim() && m.Password == request.Password);
        if (majstor != null) return Ok(new { id = majstor.Id, uloga = "Majstor" });

        return Unauthorized("Pogrešan email ili lozinka!");
    }

    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterRequest request)
    {
        if (request.Role == "Majstor")
        {
            if (await _context.Majstori.AnyAsync(m => m.Email == request.Email)) return BadRequest("Već postoji.");
            _context.Majstori.Add(new Majstor { Ime = request.Ime, Prezime = request.Prezime, Email = request.Email, Password = request.Password, Uloga = "Majstor", Telefon = request.Telefon, Usluga = request.Usluga });
        }
        else
        {
            if (await _context.Korisnici.AnyAsync(k => k.Email == request.Email)) return BadRequest("Već postoji.");
            _context.Korisnici.Add(new Korisnik { Ime = request.Ime, Prezime = request.Prezime, Email = request.Email, Password = request.Password, Uloga = "Korisnik", Telefon = request.Telefon });
        }
        await _context.SaveChangesAsync();
        return Ok("Uspješna registracija!");
    }
}


public class LoginRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}

public class RegisterRequest
{
    public string Ime { get; set; } = string.Empty;
    public string Prezime { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string Telefon { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public string? Usluga { get; set; }
}