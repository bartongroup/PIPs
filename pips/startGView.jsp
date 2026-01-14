<%@ page language="java"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<%
    String protID = sanitize.cleanProtID(request.getParameter("protID"));
    String hazardLR = Double.toString(Double.parseDouble(request.getParameter("lrCutOff"))*400);
    int dotLoc = hazardLR.indexOf(".");
    if (dotLoc<0) {
        dotLoc = hazardLR.length();
    }
    hazardLR = hazardLR.substring(0, dotLoc);
    String lrCutOff = sanitize.cleanLR(hazardLR.substring(0, dotLoc));
    Integer depth = sanitize.cleanDepth(request.getParameter("depth"));
    String children = sanitize.cleanChildren(request.getParameter("children"));
    
    SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
    String date = formatter.format(System.currentTimeMillis());
    String ipAddressString = "";
    if (request.getHeader("x-forwarded-for") == null) {
        ipAddressString = request.getRemoteAddr();
    } else {
        ipAddressString = request.getHeader("x-forwarded-for");
    }
    PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                    "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
    log.println(date + "\t" + ipAddressString + "\tstartGView.jsp\t" + protID + "\t" + lrCutOff + "\t" + depth + "\t" + children);
    log.close();
    
    response.setContentType("application/x-java-jnlp-file");
    response.setHeader("Expires", "0");
    response.setHeader("Content-disposition", "filename=graphView.jnlp");
    response.addDateHeader("Date", java.util.Calendar.getInstance().getTime().getTime());
    response.addDateHeader("Last-Modified", java.util.Calendar.getInstance().getTime().getTime());
%>


<?xml version="1.0" encoding="utf-8"?>
<!-- JNLP File for TOOL Application -->
<jnlp spec="1.0+" codebase="http://www.compbio.dundee.ac.uk/www-pips">

	<information>
		<title>Graph View</title>
		<vendor>GJB</vendor>
		<homepage href="http://www.compbio.dundee.ac.uk/www-pips"/>
		<description>This Java application allows to view protein protein interaction networks.
		</description>
		<offline-allowed/>
	</information>
	
	<security>
		<all-permissions/>
	</security>
	
	<resources>
		<j2se version="1.6 1.5"/>
		<jar href="pipApp.jar" main="true" download="eager"/>
		<jar href="jung-1.7.6.jar" download="eager"/>
		<jar href="dump.jar" download="eager"/>
		<jar href="mysql-connector-java-5.1.3-rc-bin.jar" download="eager"/>
		<jar href="axis.jar" download="eager"/>
                <jar href="colt.jar" download="eager"/>
		<jar href="commons-collections-3.2.jar" download="eager"/>
                <jar href="commons-discovery-0.2.jar" download="eager"/>
                <jar href="commons-logging-1.0.4.jar" download="eager"/>
                <jar href="concurrent.jar" download="eager"/>
                <jar href="jaxrpc.jar" download="eager"/>
		<jar href="resolver.jar" download="eager"/>
		<jar href="serializer.jar" download="eager"/>
                <jar href="wsdl4j-1.5.1.jar" download="eager"/>
		<jar href="xercesImpl.jar" download="eager"/>
		<jar href="xml-apis.jar" download="eager"/>
	</resources>
	
	<application-desc main-class="pipApp.graphView2">
		<argument><%=protID%></argument>
		<argument><%=lrCutOff%></argument>
		<argument><%=depth%></argument>
		<argument><%=children%></argument>
	</application-desc>


</jnlp>
