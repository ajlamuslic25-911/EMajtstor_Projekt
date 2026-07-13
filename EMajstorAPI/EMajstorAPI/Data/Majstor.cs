using EMajstorAPI.Data;
using Microsoft.EntityFrameworkCore;
using System.ComponentModel.DataAnnotations.Schema;
using System.Collections.Generic;

[Index(nameof(Email), IsUnique = true)]
public class Majstor
{
    public int Id { get; set; }
    public string? Ime { get; set; }
    public string? Prezime { get; set; }
    public string? Usluga { get; set; }
    public string Email { get; set; }
    public string Password { get; set; }
    public string Uloga { get; set; }
    public string Telefon { get; set; }
    [NotMapped]
    public double ProsjecnaOcjena { get; set; }
    public virtual ICollection<Recenzija>? Recenzije { get; set; }
    public virtual ICollection<Termin>? Termini { get; set; }
}