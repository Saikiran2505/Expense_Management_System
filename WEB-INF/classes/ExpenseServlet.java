import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ExpenseServlet")
public class ExpenseServlet extends HttpServlet {
    private static final String DB_URL = "jdbc:mysql://localhost:3307/expense_db";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "root";

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user_id") == null) {
            response.sendRedirect("log.html");
            return;
        }

        // Get data from session and form
        String userId = (String) session.getAttribute("user_id");
        String date = request.getParameter("date");
        String category = request.getParameter("category");
        String notes = request.getParameter("notes");
        String amountStr = request.getParameter("amount");
        String payment = request.getParameter("payment");

        try {
            double amount = Double.parseDouble(amountStr);
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Using Try-with-Resources to auto-close Connection
            try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
                
                int categoryId = -1;

                // 1. Check if this specific user already has this category name
                String catSql = "SELECT categoryid FROM category WHERE category_name=? AND userid=?";
                try (PreparedStatement catPs = con.prepareStatement(catSql)) {
                    catPs.setString(1, category);
                    catPs.setString(2, userId);
                    try (ResultSet catRs = catPs.executeQuery()) {
                        if (catRs.next()) {
                            categoryId = catRs.getInt("categoryid");
                        }
                    }
                }

                // 2. If category doesn't exist for this user, create it and get the new ID
                if (categoryId == -1) {
                    String insertCat = "INSERT INTO category(category_name, userid) VALUES (?, ?)";
                    try (PreparedStatement insertPs = con.prepareStatement(insertCat, Statement.RETURN_GENERATED_KEYS)) {
                        insertPs.setString(1, category);
                        insertPs.setString(2, userId);
                        insertPs.executeUpdate();
                        
                        try (ResultSet keys = insertPs.getGeneratedKeys()) {
                            if (keys.next()) {
                                categoryId = keys.getInt(1); // Retrieves the auto-incremented ID
                            }
                        }
                    }
                }

                // 3. Insert the expense using the unique categoryId
                String sql = "INSERT INTO expense(amount, date, description, userid, categoryid, payment_method) VALUES(?,?,?,?,?,?)";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setDouble(1, amount);
                    ps.setString(2, date);
                    ps.setString(3, notes);
                    ps.setString(4, userId);
                    ps.setInt(5, categoryId);
                    ps.setString(6, payment);
                    ps.executeUpdate();
                }

                response.sendRedirect("expense.jsp?msg=Expense+Saved");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("expense.jsp?msg=Invalid+Amount");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("expense.jsp?msg=Error+Occurred");
        }
    }
}