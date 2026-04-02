<%@ page import="java.sql.*" %>
<%
    // Check login using session
    if(session == null || session.getAttribute("user_id") == null){
        response.sendRedirect("log.html");
        return;
    }
    String userId = (String) session.getAttribute("user_id");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Expense Report</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
body { background: #f8f9fa; font-family: 'Segoe UI', sans-serif; }
h3 { margin-bottom: 20px; text-align:center; color:#004d40; }
.card { padding: 15px; margin-bottom: 20px; box-shadow:0 3px 10px rgba(0,0,0,0.1); border-radius:10px; background:white; }
table { background: white; border-radius:10px; box-shadow:0 3px 10px rgba(0,0,0,0.1); }
th, td { padding:10px; text-align:center; vertical-align:middle; }
.btn-danger-sm { background:#dc3545; color:white; border:none; border-radius:5px; padding:4px 10px; font-size:13px; cursor:pointer; }
.btn-danger-sm:hover { background:#a71d2a; }
</style>
</head>
<body>
<div class="container mt-2">
<h3>Expense Report</h3>

<%
if(msg != null) {
    String alertClass = msg.contains("Deleted") ? "alert-success" : (msg.contains("Error") ? "alert-danger" : "alert-info");
%>
<div id="reportMsg" class="alert <%= alertClass %> text-center"><%= msg.replace("+"," ") %></div>
<%
}
%>

<div class="row">
    <div class="col-md-6">
        <div class="card">
            <h5>Total Expense per Month</h5>
            <canvas id="monthlyChart"></canvas>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card">
            <h5>Expenses by Category</h5>
            <canvas id="categoryChart"></canvas>
        </div>
    </div>
</div>

<div class="card mt-3">
    <h5>All Expenses</h5>
    <table class="table table-bordered mt-2">
        <thead class="table-dark">
            <tr>
                <th>#</th>
                <th>Category</th>
                <th>Date</th>
                <th>Amount (Rs.)</th>
                <th>Payment Method</th>
                <th>Notes</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
<%
Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

String months = "";
String totals = "";
String categories = "";
String catTotals = "";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection("jdbc:mysql://localhost:3307/expense_db", "root", "root");

    // All expenses table
    ps = conn.prepareStatement(
        "SELECT e.expenseid, c.category_name, e.date, e.amount, e.payment_method, e.description " +
        "FROM expense e JOIN category c ON e.categoryid = c.categoryid " +
        "WHERE e.userid=? ORDER BY e.date DESC"
    );
    ps.setString(1, userId);
    rs = ps.executeQuery();
    int sno = 1;
    while(rs.next()){
        int expId = rs.getInt("expenseid");
%>
<tr>
    <td><%= sno++ %></td>
    <td><%= rs.getString("category_name") %></td>
    <td><%= rs.getDate("date") %></td>
    <td>Rs. <%= String.format("%.2f", rs.getDouble("amount")) %></td>
    <td><%= rs.getString("payment_method") != null ? rs.getString("payment_method") : "-" %></td>
    <td><%= rs.getString("description") != null ? rs.getString("description") : "-" %></td>
    <td>
        <button class="btn-danger-sm"
            onclick="confirmDelete(<%= expId %>)">Delete</button>
    </td>
</tr>
<%
    }
    rs.close();
    ps.close();

    // Monthly chart data
    ps = conn.prepareStatement(
        "SELECT DATE_FORMAT(e.date,'%Y-%m') as month, SUM(e.amount) as total " +
        "FROM expense e WHERE e.userid=? GROUP BY month ORDER BY month"
    );
    ps.setString(1, userId);
    rs = ps.executeQuery();
    while(rs.next()){
        months += "'" + rs.getString("month") + "',";
        totals += rs.getDouble("total") + ",";
    }
    if(months.length()>0){ months = months.substring(0,months.length()-1); totals = totals.substring(0,totals.length()-1); }
    rs.close();
    ps.close();

    // Category chart data
    ps = conn.prepareStatement(
        "SELECT c.category_name, SUM(e.amount) as total " +
        "FROM expense e JOIN category c ON e.categoryid = c.categoryid " +
        "WHERE e.userid=? GROUP BY c.category_name"
    );
    ps.setString(1, userId);
    rs = ps.executeQuery();
    while(rs.next()){
        categories += "'" + rs.getString("category_name") + "',";
        catTotals += rs.getDouble("total") + ",";
    }
    if(categories.length()>0){ categories = categories.substring(0,categories.length()-1); catTotals = catTotals.substring(0,catTotals.length()-1); }

} catch(Exception e){
    e.printStackTrace();
} finally {
    try { if(rs != null) rs.close(); } catch(Exception e){}
    try { if(ps != null) ps.close(); } catch(Exception e){}
    try { if(conn != null) conn.close(); } catch(Exception e){}
}
%>
        </tbody>
    </table>
</div>

<script>
const ctxMonth = document.getElementById('monthlyChart').getContext('2d');
new Chart(ctxMonth, {
    type: 'bar',
    data: { labels: [<%= months %>], datasets:[{label:'Total Expense (Rs.)',data:[<%= totals %>],backgroundColor:'rgba(0,77,64,0.7)',borderColor:'rgba(0,77,64,1)',borderWidth:1}] },
    options:{ responsive:true, scales:{ y:{ beginAtZero:true } } }
});

const ctxCat = document.getElementById('categoryChart').getContext('2d');
new Chart(ctxCat, {
    type: 'pie',
    data: { labels: [<%= categories %>], datasets:[{label:'Expense by Category',data:[<%= catTotals %>],
        backgroundColor:['rgba(0,77,64,0.7)','rgba(255,193,7,0.7)','rgba(220,53,69,0.7)','rgba(0,123,255,0.7)','rgba(255,87,34,0.7)']}] },
    options:{ responsive:true }
});

function confirmDelete(id) {
    if(confirm("Are you sure you want to delete this expense?")) {
        window.location.href = "DeleteExpenseServlet?id=" + id;
    }
}

// Auto-hide message after 3 seconds
window.onload = function() {
    const msgBox = document.getElementById("reportMsg");
    if(msgBox) {
        setTimeout(function(){ msgBox.style.display = "none"; }, 3000);
    }
};
</script>
</div>
</body>
</html>