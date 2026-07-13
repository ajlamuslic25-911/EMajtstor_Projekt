using System.ComponentModel.DataAnnotations;

namespace EMajstorAPI.Data
{
    public class Recenzija
    {
        public int Id { get; set; }

        [Range(1, 5, ErrorMessage = "Ocjena mora biti između 1 i 5.")]
        public int Ocjena { get; set; }

        public string Komentar { get; set; }

        public int MajstorId { get; set; }
        public virtual Majstor? Majstor { get; set; }
        public int KorisnikId { get; set; }
        public virtual Korisnik? Korisnik { get; set; }
    }
}