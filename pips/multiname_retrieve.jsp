<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import="org.apache.tomcat.*" %>

<jsp:useBean id="protList" scope="session" class="PIPs.ProtNameBean" />
<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />
<jsp:setProperty name="protList" property="*" />

    
    
    <%
        //Check the JDBC modules exist
        try {
            Class.forName("com.mysql.jdbc.Driver");
        } catch(ClassNotFoundException msg) {
            out.println("Error loading driver: " + msg.getMessage());
        }
        
        String pList = protList.getNames();
        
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
        log.println(date + "\t" + ipAddressString + "\tmultiname_retrieve.jsp.jsp");
        log.close();
        
        if (pList==null) {
            out.println("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01//EN\">" +
            "<html><head>" +
            "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">" +
            "<META HTTP-EQUIV=\"Refresh\" CONTENT=\"0; URL=search.jsp?m="+pList+"\">" +
            "<title>Predicted human protein-protein interaction browser</title>" +
            "<LINK REL=stylesheet HREF=\"style.css\" TYPE=\"text/css\">" +
            "</head><body>");
        } else {

            ArrayList protIDs = sanitize.cleanProtList(pList);

            //Create connection
            try {
                Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
                Statement statement = connection.createStatement();

                //Set up query
                ResultSet rsTag;

                String sqlQuery1, sqlQuery2, protID, name, protName, preferredAccession;
                int rsSize = 0;
                out.println("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01//EN\">" +
                            "<html><head>" +
                            "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">" +
                            "<title>Predicted human protein-protein interaction browser</title>" +
                            "<LINK REL=stylesheet HREF=\"style.css\" TYPE=\"text/css\">" +
                            "</head><body>");
                out.println("<div class=\"headerImage\">" +
                "        <a href=\"http://www.dundee.ac.uk\"><img src=\"images/logo_clear_small.png\" border=\"0\"></a>" +
                "    </div>" +
                "    <div class=\"headerTitle\">" +
                "        <a href=\"index.jsp\"><img src=\"images/pips-title.png\" border=\"0\"></a>" +
                "    </div>" +
                "    <div class=\"menuCol\">" +
                "        <TABLE width=\"100%\">" +
                "            <TR>" +
                "                <TD><A href=\"index.jsp\">Home</A></TD>" +
                "            </TR>" +
                "            <TR>" +
                "                <TD><A href=\"search.jsp\">Advanced Search</A></TD>" +
                "            </TR>" +
                "            <TR>" +
                "                <TD><A href=\"HelpDoc.jsp\">Help</A></TD>" +
                "            </TR>" +
                "            <TR>" +
                "                <TD><A href=\"updates.jsp\">Update History</A></TD>" +
                "            </TR>" +
                "            <TR>" +
                "               <TD><A href=\"dbStats.jsp\">Statistics</A></TD>" +
                "            </TR>" +
                "            <TR>" +
                "               <TD><A href=\"dbStats.jsp\">Downloads</A></TD>" +
                "            </TR>" +
                "            <TR>" +
                "                <TD><A href=\"http://www.compbio.dundee.ac.uk\">The Barton Group</A></TD>" +
                "            </TR>" +
                "        </TABLE>" +
                "    </div>" +
                "    <div class=mainPage>");
                out.println("<h3>Search Results Page</h3>");

                out.println("<p>" +
                "Below is a list of the proteins that you have searched for. Entries in gray do " +
                "not have a record within the database. If VOID is displayed, then the identifier was not " +
                "a valid protein identifier. Please use UniProt identifiers (legacy IPI is still accepted)." +
                "</p>");

                out.println("<TABLE border=\"1\" width=\"650\">");
                out.println("<TR>" +
                            "<TD rowspan=2>Your Protein</TD>" +
                            "<TD rowspan=2>Protein Name</TD>" +
                            "<TD colspan=6>No. Predicted Interactions with " +
                            "<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">Scores</A> &ge;:</TD>" +
                            //"<TD rowspan=2>BIND" +
                            //"<TD rowspan=2>DIP" +
                            //"<TD rowspan=2>HPRD" +
                            //"<TD rowspan=2>OPHID" +
                            "</TR><TR>" +
                            "<TD>1</TD>" +
                            "<TD>2.5</TD>" +
                            "<TD>12.5</TD>" +
                            "<TD>25</TD>" +
                            "<TD>250</TD>" +
                            "<TD>2500</TD>" +
                            "</TR>");

                for (int i=0; i<protIDs.size() && i<20; i++) {
                    protName = (String)protIDs.get(i);
                    protID = null;
                    name = null;
                    preferredAccession = null;
                    rsSize = 0;
                    sqlQuery1 = "select ID, Name, COALESCE((select min(oa.Accession) from Other_Accession as oa where oa.Protein_ID = Protein.ID and oa.Source=\"SwissProt\"), Accession) as PreferredAccession from Protein where Accession = \""+protName+"\"";
                    rsTag = statement.executeQuery(sqlQuery1);
                    while (rsTag.next() && rsSize==0) {
                        protID = rsTag.getString("ID");
                        name = rsTag.getString("Name");
                        preferredAccession = rsTag.getString("PreferredAccession");
                        rsSize = rsSize + 1;
                    }

                    if (rsSize == 0) {
                        sqlQuery2 = "select Protein_ID, Name, COALESCE((select min(oa2.Accession) from Other_Accession as oa2 where oa2.Protein_ID = Protein.ID and oa2.Source=\"SwissProt\"), Protein.Accession) as PreferredAccession from Other_Accession as o, Protein where ID = Protein_ID and o.Accession = \""+protName+"\"";
                        rsTag = statement.executeQuery(sqlQuery2);
                        while (rsTag.next()) {
                            protID = rsTag.getString("Protein_ID");
                            name = rsTag.getString("Name");
                            preferredAccession = rsTag.getString("PreferredAccession");
                            rsSize = rsSize + 1;
                        }
                    }
                    rsTag.close();

                    if (rsSize > 0) {
                        if (preferredAccession == null || preferredAccession.length() == 0) {
                            preferredAccession = protName;
                        }
                        rsTag = statement.executeQuery("select * from Protein_InteractionCount where Protein_ID="+protID);


                        while (rsTag.next()) {
                            out.println("<TR><TD>" + protName + "</TD><TD><A href=Identifier.jsp?ID="+protID+"&Interactions=Prot&LR=400&modules=off title=\"View Protein Details\">" + name + "</A></TD>");
                            out.println("" +
                            "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+preferredAccession+"&LR_check=\"on\"&LR=1&Modules_check=on title=\"View Interactions\">"+rsTag.getString(2)+"</A></TD>" +
                            "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+preferredAccession+"&LR_check=\"on\"&LR=2.5&Modules_check=on title=\"View Interactions\">"+rsTag.getString(3)+"</A></TD>" +
                            "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+preferredAccession+"&LR_check=\"on\"&LR=12.5&Modules_check=on title=\"View Interactions\">"+rsTag.getString(4)+"</A></TD>" +
                            "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+preferredAccession+"&LR_check=\"on\"&LR=25&Modules_check=on title=\"View Interactions\">"+rsTag.getString(5)+"</A></TD>" +
                            "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+preferredAccession+"&LR_check=\"on\"&LR=250&Modules_check=on title=\"View Interactions\">"+rsTag.getString(6)+"</A></TD>" +
                            "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+preferredAccession+"&LR_check=\"on\"&LR=2500&Modules_check=on title=\"View Interactions\">"+rsTag.getString(7)+"</A></TD>");
                        }
                        out.print("</TR>");
                        rsTag.close();
                    } else {
                        out.println("<TR><TD><font color=\"#696969\">" + protName + "</TD><TD>N/A</TD>");
                        out.println("" +
                            "<TD>N/A</TD>" +
                            "<TD>N/A</TD>" +
                            "<TD>N/A</TD>" +
                            "<TD>N/A</TD>" +
                            "<TD>N/A</TD>" +
                            "<TD>N/A</TD></FONT></TR>");
                    }
                }

                out.println("</TABLE></div>");

            } catch (Exception e) {
                out.println("SQL error 1:<p>"+e.getMessage()+"</p>");
            }
        }
    %>
    <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
