<%@ page import="java.sql.*, java.util.*, java.time.*" %>
    <% if(session==null || session.getAttribute("user_id")==null){ response.sendRedirect("log.html"); return; } String
        userId=(String) session.getAttribute("user_id"); // Default: current month String
        selectedMonth=request.getParameter("month"); if(selectedMonth==null || selectedMonth.isEmpty()){ LocalDate
        now=LocalDate.now(); selectedMonth=now.getYear() + "-" + String.format("%02d", now.getMonthValue()); } %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <title>Monthly Expenditure Report</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
            <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
            <style>
                body {
                    background: #f0f4f8;
                    font-family: 'Segoe UI', sans-serif;
                }

                h3 {
                    text-align: center;
                    color: #004d40;
                    margin-bottom: 20px;
                }

                .card {
                    background: white;
                    border-radius: 12px;
                    box-shadow: 0 3px 12px rgba(0, 0, 0, 0.1);
                    padding: 20px;
                    margin-bottom: 20px;
                }

                .summary-box {
                    background: linear-gradient(135deg, #004d40, #00796b);
                    color: white;
                    border-radius: 12px;
                    padding: 20px;
                    text-align: center;
                    margin-bottom: 20px;
                }

                .summary-box h2 {
                    font-size: 2.5rem;
                    font-weight: bold;
                }

                .summary-box p {
                    margin: 0;
                    font-size: 1.1rem;
                    opacity: 0.9;
                }

                .cat-badge {
                    display: inline-block;
                    padding: 4px 10px;
                    border-radius: 20px;
                    font-size: 13px;
                    font-weight: 600;
                }

                th,
                td {
                    text-align: center;
                    vertical-align: middle;
                    padding: 10px;
                }

                .month-form {
                    max-width: 350px;
                    margin: 0 auto 25px auto;
                    display: flex;
                    gap: 10px;
                }

                .btn-teal {
                    background: #004d40;
                    color: white;
                    border: none;
                }

                .btn-teal:hover {
                    background: #00332c;
                    color: white;
                }
            </style>
        </head>

        <body>
            <div class="container mt-3">
                <h3>Monthly Expenditure Report</h3>

                <!-- Month Selector -->
                <form method="get" action="monthly_report.jsp" class="month-form">
                    <input type="month" class="form-control" name="month" value="<%= selectedMonth %>" required>
                    <button type="submit" class="btn btn-teal px-4">View</button>
                </form>

                <% Connection conn=null; PreparedStatement ps=null; ResultSet rs=null; double totalForMonth=0; String
                    catLabels="" ; String catData="" ; String[]
                    bgColors={"rgba(0,77,64,0.8)","rgba(255,193,7,0.8)","rgba(220,53,69,0.8)","rgba(0,123,255,0.8)","rgba(255,87,34,0.8)"};
                    int colorIdx=0; String colorsUsed="" ; try { Class.forName("com.mysql.cj.jdbc.Driver");
                    conn=DriverManager.getConnection("jdbc:mysql://localhost:3307/expense_db","root","root"); // Total
                    for selected month
                    ps=conn.prepareStatement( "SELECT SUM(amount) as total FROM expense WHERE userid=? AND DATE_FORMAT(date,'%Y-%m')=?"
                    ); ps.setString(1, userId); ps.setString(2, selectedMonth); rs=ps.executeQuery(); if(rs.next() &&
                    rs.getString("total") !=null){ totalForMonth=rs.getDouble("total"); } rs.close(); ps.close(); //
                    Category-wise breakdown for chart
                    ps=conn.prepareStatement( "SELECT c.category_name, SUM(e.amount) as total "
                    + "FROM expense e JOIN category c ON e.categoryid=c.categoryid "
                    + "WHERE e.userid=? AND DATE_FORMAT(e.date,'%Y-%m')=? "
                    + "GROUP BY c.category_name ORDER BY total DESC" ); ps.setString(1, userId); ps.setString(2,
                    selectedMonth); rs=ps.executeQuery(); while(rs.next()){ catLabels +="'" +
                    rs.getString("category_name") + "'," ; catData +=rs.getDouble("total") + "," ; colorsUsed +="'" +
                    bgColors[colorIdx % bgColors.length] + "'," ; colorIdx++; } if(catLabels.length()>0){
                    catLabels=catLabels.substring(0,catLabels.length()-1);
                    catData=catData.substring(0,catData.length()-1);
                    colorsUsed=colorsUsed.substring(0,colorsUsed.length()-1); }
                    rs.close(); ps.close();

                    } catch(Exception e){ e.printStackTrace(); }
                    %>

                    <!-- Summary Card -->
                    <div class="summary-box">
                        <p>Total Spent in <strong>
                                <%= selectedMonth %>
                            </strong></p>
                        <h2>Rs. <%= String.format("%.2f", totalForMonth) %>
                        </h2>
                    </div>

                    <div class="row">
                        <!-- Category Breakdown Chart -->
                        <div class="col-md-5">
                            <div class="card">
                                <h5>Category Breakdown</h5>
                                <% if(catLabels.isEmpty()){ %>
                                    <p class="text-muted text-center mt-3">No expenses found for this month.</p>
                                    <% } else { %>
                                        <canvas id="catPieChart"></canvas>
                                        <% } %>
                            </div>
                        </div>

                        <!-- Category-wise Table -->
                        <div class="col-md-7">
                            <div class="card">
                                <h5>Category-wise Summary</h5>
                                <table class="table table-bordered mt-2">
                                    <thead class="table-dark">
                                        <tr>
                                            <th>#</th>
                                            <th>Category</th>
                                            <th>Total Amount (Rs.)</th>
                                            <th>% of Month</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% try {
                                            ps=conn.prepareStatement( "SELECT c.category_name, SUM(e.amount) as total "
                                            + "FROM expense e JOIN category c ON e.categoryid=c.categoryid "
                                            + "WHERE e.userid=? AND DATE_FORMAT(e.date,'%Y-%m')=? "
                                            + "GROUP BY c.category_name ORDER BY total DESC" ); ps.setString(1, userId);
                                            ps.setString(2, selectedMonth); rs=ps.executeQuery(); int sno=1;
                                            while(rs.next()){ double rowTotal=rs.getDouble("total"); double
                                            pct=(totalForMonth> 0) ? (rowTotal / totalForMonth * 100) : 0;
                                            %>
                                            <tr>
                                                <td>
                                                    <%= sno++ %>
                                                </td>
                                                <td>
                                                    <%= rs.getString("category_name") %>
                                                </td>
                                                <td>Rs. <%= String.format("%.2f", rowTotal) %>
                                                </td>
                                                <td>
                                                    <div class="progress" style="height:18px;">
                                                        <% String widthStyle = "width: " + String.format(java.util.Locale.US, "%.1f", pct) + "%;"; %>
                                                        <div class="progress-bar bg-success" style="<%= widthStyle %>">
                                                            <%= String.format("%.1f", pct) %>%
                                                        </div>
                                                    </div>
                                                </td>
                                            </tr>
                                            <% } rs.close(); ps.close(); } catch(Exception e){ e.printStackTrace(); } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Detailed Expense List for the Month -->
                    <div class="card">
                        <h5>Detailed Expenses for <%= selectedMonth %>
                        </h5>
                        <table class="table table-striped mt-2">
                            <thead class="table-dark">
                                <tr>
                                    <th>#</th>
                                    <th>Date</th>
                                    <th>Category</th>
                                    <th>Amount (Rs.)</th>
                                    <th>Payment Method</th>
                                    <th>Notes</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% try {
                                    ps=conn.prepareStatement( "SELECT e.expenseid, e.date, c.category_name, e.amount, e.payment_method, e.description "
                                    + "FROM expense e JOIN category c ON e.categoryid=c.categoryid "
                                    + "WHERE e.userid=? AND DATE_FORMAT(e.date,'%Y-%m')=? ORDER BY e.date DESC" );
                                    ps.setString(1, userId); ps.setString(2, selectedMonth); rs=ps.executeQuery(); int
                                    sno2=1; boolean hasRows=false; while(rs.next()){ hasRows=true; String
                                    desc=rs.getString("description"); if(desc==null || desc.trim().isEmpty()) desc="-" ;
                                    %>
                                    <tr>
                                        <td>
                                            <%= sno2++ %>
                                        </td>
                                        <td>
                                            <%= rs.getDate("date") %>
                                        </td>
                                        <td>
                                            <%= rs.getString("category_name") %>
                                        </td>
                                        <td>Rs. <%= String.format("%.2f", rs.getDouble("amount")) %>
                                        </td>
                                        <td>
                                            <%= rs.getString("payment_method") !=null ? rs.getString("payment_method")
                                                : "-" %>
                                        </td>
                                        <td>
                                            <%= desc %>
                                        </td>
                                        <td>
                                            <button
                                                style="background:#dc3545;color:white;border:none;border-radius:5px;padding:4px 10px;font-size:13px;cursor:pointer;"
                                                onclick="confirmDelete(<%= rs.getInt(" expenseid") %>, '<%=
                                                    selectedMonth %>')">Delete</button>
                                        </td>
                                    </tr>
                                    <% } if(!hasRows){ %>
                                        <tr>
                                            <td colspan="7" class="text-muted">No expenses found for this month.</td>
                                        </tr>
                                        <% } rs.close(); ps.close(); } catch(Exception e){ e.printStackTrace(); }
                                            finally { try { if(rs !=null) rs.close(); } catch(Exception e2){} try {
                                            if(ps !=null) ps.close(); } catch(Exception e2){} try { if(conn !=null)
                                            conn.close(); } catch(Exception e2){} } %>
                            </tbody>
                        </table>
                    </div>

                    <script>
<% if (!catLabels.isEmpty()) { %>
const ctxPie = document.getElementById('catPieChart').getContext('2d');
                            new Chart(ctxPie, {
                                type: 'doughnut',
                                data: {
                                    labels: [<%= catLabels %>],
                                    datasets: [{
                                        data: [<%= catData %>],
                                        backgroundColor: [<%= colorsUsed %>],
                                        borderWidth: 2
                                    }]
                                },
                                options: { responsive: true, plugins: { legend: { position: 'bottom' } } }
                            });
<% } %>

                            function confirmDelete(id, month) {
                                if (confirm("Delete this expense?")) {
                                    window.location.href = "DeleteExpenseServlet?id=" + id + "&redirect=monthly_report.jsp%3Fmonth=" + month;
                                }
                            }
                    </script>
            </div>
        </body>

        </html>