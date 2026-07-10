<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String bookId = request.getParameter("id");
    if(bookId == null) {
        response.sendRedirect("userBooks.jsp");
        return;
    }
    
    Integer userId = (Integer)session.getAttribute("userId");
    String bookTitle = "";
    String pdfFile = "";
    int currentPage = 1;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
        
        // Get book details
        PreparedStatement pstmt = conn.prepareStatement("SELECT * FROM books WHERE id=?");
        pstmt.setString(1, bookId);
        ResultSet rs = pstmt.executeQuery();
        
        if(rs.next()) {
            bookTitle = rs.getString("title");
            pdfFile = rs.getString("pdf_file");
        }
        
        // Get reading progress
        pstmt = conn.prepareStatement("SELECT last_page FROM reading_history WHERE user_id=? AND book_id=?");
        pstmt.setInt(1, userId);
        pstmt.setString(2, bookId);
        rs = pstmt.executeQuery();
        
        if(rs.next()) {
            currentPage = rs.getInt("last_page");
        }
        
        // Update view count
        pstmt = conn.prepareStatement("UPDATE books SET views = views + 1 WHERE id=?");
        pstmt.setString(1, bookId);
        pstmt.executeUpdate();
        
        conn.close();
    } catch(Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reading: <%= bookTitle %> - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/2.16.105/pdf.min.js"></script>
    <style>
        #pdf-viewer {
            background: #525659;
            padding: 20px;
            border-radius: 10px;
            min-height: 800px;
        }
        
        #pdf-canvas {
            display: block;
            margin: 0 auto;
            max-width: 100%;
            height: auto;
            box-shadow: 0 5px 15px rgba(0,0,0,0.3);
        }
        
        .pdf-controls {
            background: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 20px;
        }
        
        .page-info {
            font-size: 16px;
            color: #333;
        }
        
        .page-input {
            width: 60px;
            text-align: center;
            padding: 8px;
            border: 2px solid #e2e8f0;
            border-radius: 5px;
        }
    </style>
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Reading: <%= bookTitle %></h1>
            </div>
            <nav class="nav">
                <a href="userDashboard.jsp">Dashboard</a>
                <a href="userBooks.jsp">Browse Books</a>
                <a href="userSubscribe.jsp">Subscription</a>
                <a href="userProfile.jsp">Profile</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <div id="pdf-viewer">
            <div class="pdf-controls">
                <button class="btn btn-secondary" id="prev-page">← Previous</button>
                <span class="page-info">
                    Page <span id="current-page"><%= currentPage %></span> of <span id="total-pages">0</span>
                </span>
                <button class="btn btn-secondary" id="next-page">Next →</button>
                <input type="number" id="page-number" class="page-input" min="1" value="<%= currentPage %>">
                <button class="btn btn-primary" id="go-to-page">Go</button>
            </div>
            
            <canvas id="pdf-canvas"></canvas>
        </div>

        <div style="margin-top: 20px; text-align: center;">
            <a href="userBooks.jsp" class="btn btn-secondary">Back to Books</a>
        </div>

        <footer class="footer">
            <p>&copy; 2024 Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>

    <script>
        // PDF.js configuration
        pdfjsLib.GlobalWorkerOptions.workerSrc = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/2.16.105/pdf.worker.min.js';
        
        let pdfDoc = null;
        let pageNum = <%= currentPage %>;
        let pageRendering = false;
        let pageNumPending = null;
        const scale = 1.5;
        const canvas = document.getElementById('pdf-canvas');
        const ctx = canvas.getContext('2d');
        
        // Load PDF
        const pdfUrl = 'pdfs/<%= pdfFile %>';
        
        pdfjsLib.getDocument(pdfUrl).promise.then(function(pdfDoc_) {
            pdfDoc = pdfDoc_;
            document.getElementById('total-pages').textContent = pdfDoc.numPages;
            
            // Initial/first page rendering
            renderPage(pageNum);
        }).catch(function(error) {
            console.error('Error loading PDF:', error);
            alert('Unable to load the PDF file. Please ensure the file exists in the pdfs folder.');
        });
        
        function renderPage(num) {
            pageRendering = true;
            
            pdfDoc.getPage(num).then(function(page) {
                const viewport = page.getViewport({scale: scale});
                canvas.height = viewport.height;
                canvas.width = viewport.width;
                
                const renderContext = {
                    canvasContext: ctx,
                    viewport: viewport
                };
                
                const renderTask = page.render(renderContext);
                
                renderTask.promise.then(function() {
                    pageRendering = false;
                    
                    if (pageNumPending !== null) {
                        renderPage(pageNumPending);
                        pageNumPending = null;
                    }
                    
                    // Update page display
                    document.getElementById('current-page').textContent = num;
                    document.getElementById('page-number').value = num;
                    
                    // Save reading progress
                    saveReadingProgress(num);
                });
            });
            
            // Update page number display
            document.getElementById('current-page').textContent = num;
        }
        
        function queueRenderPage(num) {
            if (pageRendering) {
                pageNumPending = num;
            } else {
                renderPage(num);
            }
        }
        
        function onPrevPage() {
            if (pageNum <= 1) {
                return;
            }
            pageNum--;
            queueRenderPage(pageNum);
        }
        
        function onNextPage() {
            if (pageNum >= pdfDoc.numPages) {
                return;
            }
            pageNum++;
            queueRenderPage(pageNum);
        }
        
        function saveReadingProgress(page) {
            const xhr = new XMLHttpRequest();
            xhr.open('POST', 'saveProgress.jsp', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            xhr.send('bookId=<%= bookId %>&page=' + page);
        }
        
        // Event listeners
        document.getElementById('prev-page').addEventListener('click', onPrevPage);
        document.getElementById('next-page').addEventListener('click', onNextPage);
        
        document.getElementById('go-to-page').addEventListener('click', function() {
            const pageInput = document.getElementById('page-number');
            const newPage = parseInt(pageInput.value);
            
            if (newPage >= 1 && newPage <= pdfDoc.numPages) {
                pageNum = newPage;
                queueRenderPage(pageNum);
            } else {
                alert('Please enter a valid page number between 1 and ' + pdfDoc.numPages);
            }
        });
        
        document.getElementById('page-number').addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                document.getElementById('go-to-page').click();
            }
        });
        
        // Keyboard navigation
        document.addEventListener('keydown', function(e) {
            if (e.key === 'ArrowLeft') {
                onPrevPage();
            } else if (e.key === 'ArrowRight') {
                onNextPage();
            }
        });
    </script>
</body>
</html>