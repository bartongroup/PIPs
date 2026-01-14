<%@page contentType="text/html"%>
<%@page pageEncoding="UTF-8"%>
<%@ page language="java" %>

<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN"
   "http://www.w3.org/TR/html4/loose.dtd">

<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>HelpDoc Image</title>
    </head>
    <body>
        
    <%
        String image = request.getParameter("Image");
        out.println("<img src=\"images/lrg/"+image+".png\">");
    %>
    <br>
    <a href="javascript:window.close()">Close</a>
    <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
