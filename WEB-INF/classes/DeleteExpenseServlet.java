import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/DeleteExpenseServlet")
public class DeleteExpenseServlet extends HttpServlet {
    private static final String DB_URL = "jdbc:mysql://localhost:3307/expense_db";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "root";

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user_id") == null) {
            response.sendRedirect("log.html");
            return;
        }

        String userId = (String) session.getAttribute("user_id");
        String expenseIdStr = request.getParameter("id");

        if (expenseIdStr == null || expenseIdStr.trim().isEmpty()) {
            response.sendRedirect("report.jsp?msg=Invalid+Request");
            return;
        }

        // Optional redirect URL (e.g. monthly_report.jsp?month=2026-03)
        String redirectUrl = request.getParameter("redirect");
        if (redirectUrl == null || redirectUrl.trim().isEmpty()) {
            redirectUrl = "report.jsp";
        }

        try {
            int expenseId = Integer.parseInt(expenseIdStr);
            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
                // Delete only if expense belongs to this user (security check)
                String sql = "DELETE FROM expense WHERE expenseid=? AND userid=?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, expenseId);
                    ps.setString(2, userId);
                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        response.sendRedirect(redirectUrl + (redirectUrl.contains("?") ? "&" : "?") + "msg=Expense+Deleted+Successfully");
                    } else {
                        response.sendRedirect(redirectUrl + (redirectUrl.contains("?") ? "&" : "?") + "msg=Expense+Not+Found");
                    }
                }
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("report.jsp?msg=Invalid+Expense+ID");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("report.jsp?msg=Error+Occurred");
        }
    }
}
