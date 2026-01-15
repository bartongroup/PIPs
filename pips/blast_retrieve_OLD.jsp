<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>

<jsp:include page="header.txt" />

    <div class="mainPage">
        <%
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
            
            String tag = request.getParameter("tag");
            tag = tag;
            int fStatus = 0;
            String line = null;
            
            // Determines if the required files have been returned from BLAST.
            if (tag.length()<10) {
                //out.println("1st if <br>");
                try {
                    // This file would not have been viewed or extracted
                    File f1 = new File("/fc_gpfs/gjb_lab/www-pip/query/"+tag+".tmp.1.blastpout.gz");
                    // This file has been extracted and viewed already.
                    File f2 = new File("/fc_gpfs/gjb_lab/www-pip/query/"+tag+".tmp.1.blastpout");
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
                    job_sub_string = "gunzip /fc_gpfs/gjb_lab/www-pip/query/"+tag+".tmp.1.blastpout.gz";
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
            
            if (fStatus == 1 || fStatus == 2) {
                // Parses the output files from the zipped archive.
                try {
                    FileReader g = new FileReader("/fc_gpfs/gjb_lab/www-pip/query/"+tag+".tmp.1.blastpout");
                    BufferedReader gStream = new BufferedReader(g);
                    line = gStream.readLine();
                    int i = 0;
                    String [] sline = null;
                    String [] tline = null;
                    String [] mline = null;
                    int present = 0;
                    
                    out.println("" +
                    "<p>This table details the results of the Blast analysis of your submitted" +
                    "protein sequence.   Included in the final 6 columns are the number of proteins " +
                    "that have a predicted interaction with the Predicted Human Protein.   These links " +
                    "will allow you to view the other proteins that are predicted to interact with the " +
                    "predicted human protein.</p>");
                    
                    out.println("<TABLE border=\"1\" width=\"650\">");
                    out.println("<TR>" +
                    "<TD rowspan=2>Your Protein</TD>" +
                    "<TD rowspan=2>Predicted Human Protein</TD>" +
                    "<TD rowspan=2>% Identity</TD>" +
                    "<TD rowspan=2>Alignment Length</TD>" +
                    "<TD rowspan=2>e-Value</TD>" +
                    "<TD colspan=6>No. Predicted Interactions with Likelihood Ratios of:</TD>" +
                    "</TR><TR>" +
                    "<TD>400</TD>" +
                    "<TD>1000</TD>" +
                    "<TD>5000</TD>" +
                    "<TD>10000</TD>" +
                    "<TD>100000</TD>" +
                    "<TD>1000000</TD>" +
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
                                out.println("<TD><A href=Identifier.jsp?ID="+dbLinks.getString("Protein_ID")+"&Interactions=Prot&LR=400&modules=on>"+dbLinks.getString("Name")+"</A></TD><TD>"+sline[2]+"</TD><TD>"+sline[3]+"</TD><TD>"+sline[10]+"</TD>");
                                SQLquery2 = "select * from Protein_InteractionCount where Protein_ID="+dbLinks.getString("Protein_ID");
                            }
                            //out.println("<br>"+SQLquery2);
                            if (present == 1) {
                                dbLinks = statement.executeQuery(SQLquery2);
                                while (dbLinks.next()) {
                                    out.println("" +
                                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR_check=\"on\"&LR=400&Modules_check=on>"+dbLinks.getString(2)+"</A></TD>" +
                                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR_check=\"on\"&LR=1000&Modules_check=on>"+dbLinks.getString(3)+"</A></TD>" +
                                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR_check=\"on\"&LR=5000&Modules_check=on>"+dbLinks.getString(4)+"</A></TD>" +
                                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR_check=\"on\"&LR=10000&Modules_check=on>"+dbLinks.getString(5)+"</A></TD>" +
                                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR_check=\"on\"&LR=100000&Modules_check=on>"+dbLinks.getString(6)+"</A></TD>" +
                                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+mline[1]+"&LR_check=\"on\"&LR=1000000&Modules_check=on>"+dbLinks.getString(7)+"</A></TD>");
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
                out.println("<p>Your job has not completed yet</p>");
                out.println("<p>Your unique identifier key is: " + tag + "</p>");
                out.println("<p>It is important that you keep a record of your key as" +
                        "you will need it to get your results back.");
                out.println("<p>Either click the refresh link below or go to the " +
                        "Results page and enter your query reference number. <br>Thank you</p>");
                
                out.println("<A href=blast_retrieve.jsp?tag="+tag+">REFRESH</A>");
            }
            //Close the db connection
            statement.close();
            connection.close();
        } catch (SQLException msg) {
            out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
        }
        %>
    </div>
</html>
