using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EMajstorAPI.Migrations
{
    
    public partial class DodajTelefonIUloguUKorisnik : Migration
    {
        
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "Telefon",
                table: "Korisnici",
                type: "nvarchar(max)",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Uloga",
                table: "Korisnici",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");
        }

        
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Telefon",
                table: "Korisnici");

            migrationBuilder.DropColumn(
                name: "Uloga",
                table: "Korisnici");
        }
    }
}
