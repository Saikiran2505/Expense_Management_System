<%@ page import="javax.servlet.http.*,javax.servlet.*" %>
<%
    // Check if the user is logged in
    if(session == null || session.getAttribute("user_id") == null){
        response.sendRedirect("log.html"); // redirect to login page if not logged in
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Dashboard</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<style>
body {
    font-family: 'Segoe UI', sans-serif;
    background:#f8f9fa;
    margin:0;
    overflow:hidden;
}
.navbar {
    background:#004d40;
    color:white;
    height:60px;
}
.sidebar {
    height:calc(100vh - 60px);
    background:#00695c;
    color:white;
    padding:15px;
    position:fixed;
    width:200px;
    top:60px;
}
.sidebar a {
    color:white;
    display:block;
    padding:10px 0;
    text-decoration:none;
}
.sidebar a:hover {
    background:#004d40;
    border-radius:5px;
}
.content {
    margin-left:220px;
    margin-top:60px;
    padding:10px;
    height:calc(100vh - 60px);
}
iframe {
    width:100%;
    height:100%;
    border:none;
    background:white;
    border-radius:10px;
}
</style></head>
<body>

<div class="navbar p-3 d-flex justify-content-between">
    <span>Expense Management System</span>
    <a href="LogoutServlet">Logout</a>
</div>

<div class="sidebar">
    <a href="expense.html" target="contentFrame">Add Expense</a>
    <a href="report.jsp" target="contentFrame">View Report</a>
    <a href="monthly_report.jsp" target="contentFrame">Monthly Report</a>
</div>

<div class="content">
    <!-- Default page loaded in iframe -->
    <iframe name="contentFrame" src="expense.html"></iframe>
</div>

</body>
</html>