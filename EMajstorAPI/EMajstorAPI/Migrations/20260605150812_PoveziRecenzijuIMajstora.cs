using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EMajstorAPI.Migrations
{
    
    public partial class PoveziRecenzijuIMajstora : Migration
    {
        
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "IX_Recenzije_MajstorId",
                table: "Recenzije",
                column: "MajstorId");

            migrationBuilder.AddForeignKey(
                name: "FK_Recenzije_Majstori_MajstorId",
                table: "Recenzije",
                column: "MajstorId",
                principalTable: "Majstori",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Recenzije_Majstori_MajstorId",
                table: "Recenzije");

            migrationBuilder.DropIndex(
                name: "IX_Recenzije_MajstorId",
                table: "Recenzije");
        }
    }
}
