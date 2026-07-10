<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Handle user deletion
    String deleteId = request.getParameter("delete");
    if(deleteId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
            PreparedStatement pstmt = conn.prepareStatement("DELETE FROM users WHERE id=? AND role='user'");
            pstmt.setString(1, deleteId);
            pstmt.executeUpdate();
            conn.close();
            response.sendRedirect("adminManageUsers.jsp?deleted=true");
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
    
    // Handle subscription update
    String updatePlan = request.getParameter("updatePlan");
    String userId = request.getParameter("userId");
    String newPlan = request.getParameter("newPlan");
    
    if(updatePlan != null && userId != null && newPlan != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
            PreparedStatement pstmt = conn.prepareStatement("UPDATE users SET subscription_plan=?, subscription_expiry=DATE_ADD(CURDATE(), INTERVAL 30 DAY) WHERE id=?");
            pstmt.setString(1, newPlan);
            pstmt.setString(2, userId);
            pstmt.executeUpdate();
            conn.close();
            response.sendRedirect("adminManageUsers.jsp?updated=true");
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Users - Admin Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Manage Users</h1>
            </div>
            <nav class="nav">
                <a href="adminDashboard.jsp">Dashboard</a>
                <a href="adminManageBooks.jsp">Manage Books</a>
                <a href="adminAddBook.jsp">Add Book</a>
                <a href="adminManageUsers.jsp" class="active">Manage Users</a>
                <a href="adminReports.jsp">Reports</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <% if("true".equals(request.getParameter("deleted"))) { %>
            <div style="background: #c6f6d5; color: #38a169; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                User deleted successfully!
            </div>
        <% } %>
        
        <% if("true".equals(request.getParameter("updated"))) { %>
            <div style="background: #c6f6d5; color: #38a169; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                Subscription updated successfully!
            </div>
        <% } %>

        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Full Name</th>
                        <th>Email</th>
                        <th>Subscription Plan</th>
                        <th>Expiry Date</th>
                        <th>Joined Date</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT * FROM users WHERE role='user' ORDER BY id DESC");
                            
                            while(rs.next()) {
                                int id = rs.getInt("id");
                                String fullname = rs.getString("fullname");
                                String email = rs.getString("email");
                                String plan = rs.getString("subscription_plan");
                                String expiry = rs.getString("subscription_expiry");
                                String joined = rs.getString("created_at");
                    %>
                    <tr>
                        <td><%= id %></td>
                        <td><%= fullname %></td>
                        <td><%= email %></td>
                        <td>
                            <span class="book-category" style="background: <%= "none".equals(plan) ? "#e53e3e" : "#48bb78" %>;">
                                <%= plan.toUpperCase() %>
                            </span>
                        </td>
                        <td><%= expiry != null ? expiry : "N/A" %></td>
                        <td><%= joined %></td>
                        <td>
                            <select id="plan_<%= id %>" class="form-control" style="width: 120px; display: inline-block; margin-right: 5px; padding: 5px;">
                                <option value="none" <%= "none".equals(plan) ? "selected" : "" %>>None</option>
                                <option value="basic" <%= "basic".equals(plan) ? "selected" : "" %>>Basic</option>
                                <option value="premium" <%= "premium".equals(plan) ? "selected" : "" %>>Premium</option>
                                <option value="annual" <%= "annual".equals(plan) ? "selected" : "" %>>Annual</option>
                            </select>
                            <button onclick="updatePlan(<%= id %>)" class="btn btn-secondary" style="padding: 5px 10px; font-size: 12px;">Update</button>
                            <a href="adminManageUsers.jsp?delete=<%= id %>" class="btn btn-danger" style="padding: 5px 10px; font-size: 12px;" onclick="return confirm('Are you sure you want to delete this user? All their reading history will also be deleted.')">Delete</a>
                        </td>
                    </tr>
                    <%
                            }
                            conn.close();
                        } catch(Exception e) {
                            e.printStackTrace();
                        }
                    %>
                </tbody>
            </table>
        </div>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
    
    <script>
        function updatePlan(userId) {
            var select = document.getElementById('plan_' + userId);
            var newPlan = select.value;
            window.location.href = 'adminManageUsers.jsp?updatePlan=true&userId=' + userId + '&newPlan=' + newPlan;
        }
    </script>
</body>
</html>