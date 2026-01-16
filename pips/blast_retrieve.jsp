<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>

<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<%
    String tag = sanitize.cleanTag(request.getParameter("tag"));
    tag = tag;
    int fStatus = 0;
    String line = null;

    // Get query directory from environment variable
    String queryDir = System.getenv("BLAST_QUERY_DIR");
    if (queryDir == null) queryDir = "/opt/pips/query";

    // Determines if the required files have been returned from BLAST.
    if (tag.length()<10) {
        //out.println("1st if <br>");
        try {
            // This file would not have been viewed or extracted
            File f1 = new File(queryDir + "/" + tag + ".tmp.1.blastpout.gz");
            // This file has been extracted and viewed already.
            File f2 = new File(queryDir + "/" + tag + ".tmp.1.blastpout");
            //out.println(f1+"<br>");
            //out.println(f2+"<br>");

            if (f1.exists()) {
                fStatus = 1;
                //out.println("1<br>");
            } else if (f2.exists()) {
                fStatus = 2;
                //out.println("2<br>");
            } else {
                fStatus = 0;
                //out.println("0<br>");
            }
        } catch (SecurityException e) {
            out.println("Error 1: " + e.getMessage());
        }
    }
    
    if (fStatus == 1) {
        // This extracts the results of the BLAST search using GUNzip.
        //out.println(tag+".tmp.1.blastpout.gz has been created.");

        try {
            Runtime r = Runtime.getRuntime();
            String job_sub_string;
            job_sub_string = "gunzip " + queryDir + "/" + tag + ".tmp.1.blastpout.gz";
            //out.println(job_sub_string);
            Process p = r.exec(job_sub_string);
            BufferedReader input = new BufferedReader(new InputStreamReader(p.getInputStream()));
            String [] temp = null;
            while ((line = input.readLine()) != null) {
                //temp = line.split("\\s");
                //out.println(line);
            }
            input.close();

    /* This returns the status of the program when it was run
     * Exit Val     Meaning
     *    0         All ran as it should do
     *    1
     *    2         File Not Found
     */
            int exitVal = p.waitFor();
            //out.println("Exited with error code: " + exitVal);


        } catch (Throwable t) {
            out.println("Resultant Error: ");
            t.printStackTrace();
        }
    }

    line = null;
    
    
    //Check the JDBC modules exist
    try {
        Class.forName("com.mysql.jdbc.Driver");
    } catch(ClassNotFoundException msg) {
        out.println("Error loading driver: " + msg.getMessage());
    }

    try {
        Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
        Statement statement = connection.createStatement();
        String SQLquery = "";
        String SQLquery2 = "";

        if (fStatus == 1 || fStatus == 2) {
            // Parses the output files from the zipped archive.
            try {
                %>
                <jsp:include page="header.txt" />
                <%
                out.println("<div class=\"mainPage\">");
                FileReader g = new FileReader(queryDir + "/" + tag + ".tmp.1.blastpout");
                BufferedReader gStream = new BufferedReader(g);
                line = gStream.readLine();
                int i = 0;
                String [] sline = null;
                String [] tline = null;
                String [] mline = null;
                int present = 0;

                out.println("" +
                "<p>This table details the results of the BLAST analysis of your submitted " +
                "protein sequence.   Included in the final 6 columns are the number of proteins " +
                "that have a predicted interaction with the Predicted Human Protein.   These links " +
                "will allow you to view the other proteins that are predicted to interact with the " +
                "predicted human protein.</p>");

                out.println("<TABLE border=\"1\" width=\"650\">");
                out.println("<TR>" +
                "<TD rowspan=2>Your Protein</TD>" +
                "<TD rowspan=2>Predicted Human<br>Protein Homolog</TD>" +
                "<TD rowspan=2>% Identity</TD>" +
                "<TD rowspan=2>Alignment Length</TD>" +
                "<TD rowspan=2>e-Value</TD>" +
                "<TD colspan=6>No. Predicted Interactions with Score" +
                        " (<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">?</A>) " +
                        "&ge;:</TD>" +
                "</TR><TR>" +
                "<TD>1</TD>" +
                "<TD>2.5</TD>" +
                "<TD>12.5</TD>" +
                "<TD>25</TD>" +
                "<TD>250</TD>" +
                "<TD>2500</TD>" +
                "</TR>");

                while (line != null) {
                    sline = line.split("\\t");
                    tline = sline[0].split("\\|");
                    //out.println(tline[0]);
                    if (tline[0].compareTo(tag) == 0) {
                        mline = sline[1].split("\\|");
                        SQLquery = "select Protein_ID, Name from Other_Accession as o, Protein where ID = Protein_ID and o.Accession = \""+mline[1]+"\"";
                        SQLquery2 = "";
                        //out.println("<br>"+SQLquery);

                        //Set up query
                        ResultSet dbLinks = null;
                        dbLinks = statement.executeQuery(SQLquery);
                        dbLinks.last();
                        if (dbLinks.getRow() != 0) {
                            present = 1;
                            dbLinks.first();
                            out.println("<TR><TD>"+tline[1]+"</TD>");
                            out.println("<TD><A href=\"Identifier.jsp?ID="+dbLinks.getString("Protein_ID")+"&Interactions=Prot&LR=1&modules=on\" title=\"View Protein Details\">"+dbLinks.getString("Name")+"</A></TD><TD>"+sline[2]+"</TD><TD>"+sline[3]+"</TD><TD>"+sline[10]+"</TD>");
                            SQLquery2 = "select * from Protein_InteractionCount where Protein_ID="+dbLinks.getString("Protein_ID");
                        }
                        //out.println("<br>"+SQLquery2);
                        if (present == 1) {
                            dbLinks = statement.executeQuery(SQLquery2);
                            while (dbLinks.next()) {
                                out.println("" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR=1&Modules_check=on title=\"View Interactions\">"+dbLinks.getString(2)+"</A></TD>" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR=2.5&Modules_check=on title=\"View Interactions\">"+dbLinks.getString(3)+"</A></TD>" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR=12.5&Modules_check=on title=\"View Interactions\">"+dbLinks.getString(4)+"</A></TD>" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR=25&Modules_check=on title=\"View Interactions\">"+dbLinks.getString(5)+"</A></TD>" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR=250&Modules_check=on title=\"View Interactions\">"+dbLinks.getString(6)+"</A></TD>" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR=2500&Modules_check=on title=\"View Interactions\">"+dbLinks.getString(7)+"</A></TD>");
                            }
                            present = 0;
                        }

                        out.print("</TR>");
                        dbLinks.close();
                    }
                    //out.println(line);
                    line = gStream.readLine();
                }

                out.println("</TABLE><br>");
                gStream.close();

            } catch (IOException e) {
                out.println("Error reading Blast result file");
                out.println("Error: " + e.getMessage());
            }
        } else {
            out.println("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01//EN\">" +
            "<html>" +
            "   <head>" +
            "      <meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">" +
            "      <title>Predicted human protein-protein interaction browser</title>" +
            "      <META HTTP-EQUIV=\"Refresh\" CONTENT=\"10\";>" +
            "   </head>" +
            "   <LINK REL=stylesheet HREF=\"style.css\" TYPE=\"text/css\">" +
            "<body>" +
            "" +
            "<div class=\"headerImage\">" +
            "   <a href=\"http://www.dundee.ac.uk\"><img src=\"images/logo_clear_small.png\" border=\"0\"></a>" +
            "</div>" +
            "" +
            "<div class=\"headerTitle\">" +
            "   <a href=\"index.jsp\"><img src=\"images/pips-title.png\" border=\"0\"></a>" +
            "</div>" +
            "" +
            "<div class=\"menuCol\">" +
            "   <TABLE width=\"100%\">" +
            "        <TR>" +
            "            <TD><A href=\"index.jsp\">Home</A></TD>" +
            "        </TR>" +
            "        <TR>" +
            "            <TD><A href=\"search.jsp\">Advanced Search</A></TD>" +
            "        </TR>" +
            "        <TR>" +
            "            <TD><A href=\"HelpDoc.jsp\">Help</A></TD>" +
            "        </TR>" +
            "        <TR>" +
            "            <TD><A href=\"updates.jsp\">Update History</A></TD>" +
            "        </TR>" +
            "        <TR>" +
            "            <TD><A href=\"dbStats.jsp\">Statistics</A></TD>" +
            "        </TR>" +
            "        <TR>" +
            "            <TD><A href=\"dbStats.jsp\">Downloads</A></TD>" +
            "        </TR>" +
            "        <TR>" +
            "            <TD><A href=\"http://www.compbio.dundee.ac.uk\">The Barton Group</A></TD>" +
            "        </TR>" +
            "    </TABLE>" +
            "</div>");
            out.println("<div class=\"mainPage\">");
            out.println("<p>Your job has not completed yet</p>");
            out.println("<p>Your unique identifier key is: " + tag + "</p>");
            out.println("<p>It is important that you keep a record of your key as " +
                    "you will need it to get your results back.");
            out.println("<p>This page will automatically refresh every 10sec until your " +
                    "results are ready for collection. If you want to force a refresh of the " +
                    "page please click on the refresh button below." +
                    "</p>");
            out.println("<FORM name=\"reload\" action=\"blast_retrieve.jsp\" method=\"get\">" +
            "<INPUT type=\"hidden\" name=\"tag\" value=\""+tag+"\">" +
            "<INPUT TYPE=\"submit\" VALUE=\"Refresh\">" +
            "</form>");
            out.println("<p>If you want to return at a later date to collect your results, please " +
            "make a note of your reference number. This can be entered on the sequence search " +
            "page. </p>");
            out.println("Thank you");
        }
        //Close the db connection
        statement.close();
        connection.close();
    } catch (SQLException msg) {
        out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
    }
    %>
    <br>
    </div>
    <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
