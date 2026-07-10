<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Book - Admin Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
    <script>
        function validateBookForm() {
            var title = document.getElementById("title").value;
            var author = document.getElementById("author").value;
            var category = document.getElementById("category").value;
            var pdfFile = document.getElementById("pdfFile").value;
            var errorDiv = document.getElementById("form-error");
            
            errorDiv.innerHTML = "";
            errorDiv.style.display = "none";
            
            if (title.trim() === "") {
                errorDiv.innerHTML = "Please enter the book title";
                errorDiv.style.display = "block";
                return false;
            }
            
            if (author.trim() === "") {
                errorDiv.innerHTML = "Please enter the author name";
                errorDiv.style.display = "block";
                return false;
            }
            
            if (category.trim() === "") {
                errorDiv.innerHTML = "Please enter the category";
                errorDiv.style.display = "block";
                return false;
            }
            
            if (pdfFile.trim() === "") {
                errorDiv.innerHTML = "Please enter the PDF filename";
                errorDiv.style.display = "block";
                return false;
            }
            
            return true;
        }
    </script>
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Add New Book</h1>
            </div>
            <nav class="nav">
                <a href="adminDashboard.jsp">Dashboard</a>
                <a href="adminManageBooks.jsp">Manage Books</a>
                <a href="adminAddBook.jsp" class="active">Add Book</a>
                <a href="adminManageUsers.jsp">Manage Users</a>
                <a href="adminReports.jsp">Reports</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <div class="form-container" style="max-width: 600px;">
            <h2 class="form-title">Add New Book</h2>
            
            <div id="form-error" style="background: #fed7d7; color: #e53e3e; padding: 15px; border-radius: 5px; margin-bottom: 20px; display: none;"></div>
            
            <form action="adminAddBook.jsp" method="POST" onsubmit="return validateBookForm()">
                <div class="form-group">
                    <label for="title">Book Title *</label>
                    <input type="text" id="title" name="title" class="form-control" placeholder="Enter book title" required>
                </div>
                
                <div class="form-group">
                    <label for="author">Author *</label>
                    <input type="text" id="author" name="author" class="form-control" placeholder="Enter author name" required>
                </div>
                
                <div class="form-group">
                    <label for="category">Category *</label>
                    <select id="category" name="category" class="form-control" required>
                        <option value="">Select Category</option>
                        <option value="Fiction">Fiction</option>
                        <option value="Non-Fiction">Non-Fiction</option>
                        <option value="Technology">Technology</option>
                        <option value="Business">Business</option>
                        <option value="Science">Science</option>
                        <option value="History">History</option>
                        <option value="Self-Help">Self-Help</option>
                        <option value="Biography">Biography</option>
                        <option value="Children">Children</option>
                        <option value="Other">Other</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="description">Description</label>
                    <textarea id="description" name="description" class="form-control" rows="4" placeholder="Enter book description"></textarea>
                </div>
                
                <div class="form-group">
                    <label for="pdfFile">PDF Filename *</label>
                    <input type="text" id="pdfFile" name="pdfFile" class="form-control" placeholder="e.g., book_name.pdf" required>
                    <small style="color: #666;">Place the PDF file in the 'pdfs' folder of your web application</small>
                </div>
                
                <div class="form-group">
                    <label for="pages">Number of Pages</label>
                    <input type="number" id="pages" name="pages" class="form-control" placeholder="Enter number of pages">
                </div>
                
                <div style="display: flex; gap: 10px;">
                    <button type="submit" class="btn btn-primary" style="flex: 1;">Add Book</button>
                    <a href="adminManageBooks.jsp" class="btn btn-secondary" style="flex: 1; text-align: center;">Cancel</a>
                </div>
            </form>
        </div>

        <%
            if(request.getMethod().equals("POST")) {
                String title = request.getParameter("title");
                String author = request.getParameter("author");
                String category = request.getParameter("category");
                String description = request.getParameter("description");
                String pdfFile = request.getParameter("pdfFile");
                String pagesStr = request.getParameter("pages");
                int pages = pagesStr != null && !pagesStr.isEmpty() ? Integer.parseInt(pagesStr) : 0;
                
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                    
                    PreparedStatement pstmt = conn.prepareStatement("INSERT INTO books (title, author, category, description, pdf_file, pages) VALUES (?, ?, ?, ?, ?, ?)");
                    pstmt.setString(1, title);
                    pstmt.setString(2, author);
                    pstmt.setString(3, category);
                    pstmt.setString(4, description);
                    pstmt.setString(5, pdfFile);
                    pstmt.setInt(6, pages);
                    
                    int result = pstmt.executeUpdate();
                    
                    if(result > 0) {
                        response.sendRedirect("adminManageBooks.jsp?added=true");
                    }
                    
                    conn.close();
                } catch(Exception e) {
                    e.printStackTrace();
                    %>
                    <script>
                        document.getElementById("form-error").innerHTML = "Error adding book. Please try again.";
                        document.getElementById("form-error").style.display = "block";
                    </script>
                    <%
                }
            }
        %>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>