namespace EMajstorAPI.Data
{
    public class Korisnik
    {
        public int Id { get; set; }
        public string Ime { get; set; }
        public string Prezime { get; set; }
        public string Email { get; set; }
        public string Password { get; set; }
        public string Uloga { get; set; } 
        public string? Telefon { get; set; }
    }
}