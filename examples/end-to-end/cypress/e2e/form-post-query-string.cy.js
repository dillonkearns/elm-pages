context("form POST query string", () => {
  it("keeps the page's query string when a form is submitted", () => {
    cy.visit("/signup?plan=pro");
    cy.get("input[name=email]").type("sam@example.com");
    cy.get("button").click();
    cy.contains("Thanks, you're signed up for the pro plan.");
  });
});
