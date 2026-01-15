<%@ page contentType ="text/html"%>
<%@ page pageEncoding ="UTF-8"%>
<%@ page language ="java" %>
<%@ page import ="java.sql.*" %>
<%@ page import="java.security.*" %>
<%@ page import ="java.text.*" %>
<%@ page import ="java.text.Collator.*" %>
<%@ page import = "java.util.*" %>
<%@ page import="java.io.*" %>

<jsp:useBean id="mth" scope="session" class="PIPs.SigFig" />
<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<jsp:include page="header.txt" />

    <%
    //Tests that the modules required for connecting to a server are present.
    try {
        Class.forName("com.mysql.jdbc.Driver");
    } catch(ClassNotFoundException msg) {
        out.println("Error loading driver: " + msg.getMessage());
    }
    
    //Marks the connection to the server
    try {
        Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
        Statement statement = connection.createStatement();
        
        //ResultSet rs = statement.executeQuery("select count(ID) from Protein");
        //while (rs.next()) {
        //    String c = rs.getString("count(ID)");
        //    out.println("No. of rows in db: "+c+"<br>");
        //}
        
        
        //Loads all of the variables that are required for use over the whole of the script
        
        String prot_ID = sanitize.cleanProtID(request.getParameter("Prot"));
        String interaction = request.getParameter("Interactions");
        String usrLR = sanitize.cleanLR(request.getParameter("LR"));
        //String usrLR_check = request.getParameter("LR_check");
        String modUsr = sanitize.cleanMod(request.getParameter("Modules_check"));
        String sqlQuery;
        String datasetID;
        String minLR;
        String name = "";
        String protID = "";
        boolean modules = false;
        
        
        //out.println("interactions: "+interaction+"<br>");
        //out.println("prot_ID: "+prot_ID+"<br>");
        //out.println("usrLR: "+usrLR+"<br>");
        //out.println("modUsr: "+modUsr+"<br>");
        
        if (prot_ID != null && prot_ID.length() > 0) {
            interaction = "Prot";
        } else if (request.getParameter("Prot").length() > 0) {
            interaction = "Prot";
            prot_ID = "0";
        } else {
            interaction = "All";
        }
        
        //Sets the Likelihood Ratio dependent on if a user has entered one or not
        if (usrLR != null) {
            minLR = usrLR;
        } else {
            minLR = "400";
        }
        //out.println("<br>minLR: " + minLR);
        
        
        //out.println(sqlQuery);
        
        //Which dataset to use dependent on the LR value
        int comp1 = minLR.compareTo("400");
        //out.println("<br>minLR: "+minLR+" comp2:"+comp1);
        if (comp1 < 0) {
            datasetID = "6";
        } else {
            datasetID = "7";
        }
        
        sqlQuery = "select p1.Name, p1.ID, p2.Name, p2.ID, format(Total_score,0) ";
        
        //Which interactions are to be listed, All or is a Protein listed
        if (interaction.compareTo("All") == 0) {
            sqlQuery = sqlQuery.concat("from WWWInteractionPredictions, Protein as p1, Protein as p2 where Protein1_ID = p1.ID and Protein2_ID = p2.ID and Total_score > "+minLR+" order by Total_score desc");
        } else if (interaction.compareTo("Prot") == 0) { 
            //A protein has been specified, check the Acession and name in the Protein table
            String protName = prot_ID;
            String sqlProtFind1 = "select ID, Name from Protein where Name = \""+protName+"\" or Accession = \""+protName+"\"";
            ResultSet rsProt = statement.executeQuery(sqlProtFind1);
            int rsSize = 0;
            while (rsProt.next()) {
                protID = rsProt.getString("ID");
                name = rsProt.getString("Name");
                rsSize = rsSize + 1;
                //out.println("<br>"+rsSize+" rsProt1");
                //out.println("<br>protID: "+protID);
            }
            if (rsSize == 0) {
                //If the Prot is not in the Protein tabel check the other acession numbers.
                String sqlProtFind2 = "select Protein_ID, Name from Other_Accession as o, Protein where ID = Protein_ID and o.Accession = \""+protName+"\"";
                rsProt = statement.executeQuery(sqlProtFind2);
                rsSize = 0;
                while (rsProt.next()) {
                    protID = rsProt.getString("Protein_ID");
                    //out.println(protID);<h2><a href=$home>return to search page</a></h2>
                    name = rsProt.getString("Name");
                    rsSize = rsSize + 1;
                    //out.println("<br>"+rsSize+" rsProt2");
                }
            }
            rsProt.close();
            //out.println("<br>protID: "+protID);
            if (modUsr.compareTo("off")==0) {
                sqlQuery = "select if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), p2.ID, format(Total_score,0) ";
            } else {
                sqlQuery = "select if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), truncate(Expression_score,2), truncate(Ortho_score,2), truncate(Combined_score,2), truncate(Transitive_score,2), format(Total_score,0) ";
                modules = true;
            }
            sqlQuery = sqlQuery.concat("from WWWInteractionPredictions, Protein as p1, Protein as p2 where ((p1.ID<\""+protID+"\" and p2.ID=\""+protID+"\") or (p1.ID = \""+protID+"\")) and Protein1_ID = p1.ID and Protein2_ID = p2.ID and Total_score > "+minLR+" order by Total_score desc");
            
        }
        
        //Execute complete SQL query
        //out.println("<br>Total Query: "+sqlQuery+";");
        ResultSet rs = statement.executeQuery(sqlQuery);
        rs.last();
        //out.print("<br>Test to ID no. rows in result table: "+rs.getRow());
        if (rs.getRow() != 0) {
            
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
            log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + prot_ID + "\t" + interaction + "\t" + minLR + ":" + usrLR + "\t" + modUsr + "\tFOUND");
            log.close();
            
            rs.beforeFirst();
            String modPer = "off";
            if (modules == true) {
                modPer = "on";
            }
            Hashtable intData = new Hashtable(1,1);
            ArrayList keyRing = new ArrayList();
            String concatVal, val;
            String concatInt = "";
            double ln, lr;
            while (rs.next()) {
                ArrayList pairData = new ArrayList();
                pairData.add(rs.getString(1));
                pairData.add(rs.getString(2));
                pairData.add(rs.getString(3));
                pairData.add(rs.getString(4));
                pairData.add("NULL");
                if (modules == true) {
                    lr = rs.getDouble("truncate(Expression_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/10)%1)*10;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    pairData.add(String.valueOf(ln));
                    
                    lr = rs.getDouble("truncate(Ortho_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/10)%1)*10;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    pairData.add(String.valueOf(ln));
                    
                    lr = rs.getDouble("truncate(Combined_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/10)%1)*10;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    pairData.add(String.valueOf(ln));
                    
                    lr = rs.getDouble("truncate(Transitive_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/100)%1)*100;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    pairData.add(String.valueOf(ln));
                }
                
                val = rs.getString("format(Total_score,0)");
                concatInt = "";
                for (int i=0; i<val.length(); i++) {
                    if (val.charAt(i)!=',') {
                        concatInt = concatInt + val.charAt(i);
                    }
                }
                val = concatInt;
                
                concatVal = "";
                if (val.length()>3) {
                    concatVal = concatVal + val.charAt(0);
                    concatVal = concatVal + ".";
                    concatVal = concatVal + val.charAt(1);
                    concatVal = concatVal + val.charAt(2);
                    concatVal = concatVal + "E";
                    Integer lI = new Integer(val.length()-1);
                    concatVal = concatVal + lI.toString();
                    //System.out.println(concatVal);
                } else {
                    concatVal = val;
                }
                
                pairData.add(String.valueOf(concatVal));
                String label = rs.getString(2) + "-" + rs.getString(4);
                intData.put(label, pairData);
                keyRing.add(label);
            }
            
            String protName = name;
            rs = statement.executeQuery("select distinct left(d.Name, 80) from Protein as p, DB_Object_Name as d, GOgene_association as g where d.id=g.DB_Object_Name_id and g.Protein_id=p.ID  and p.ID=\""+protID+"\";");
            while (rs.next()) {
                protName = rs.getString(1);
            }
            
            //rs.close();
            
            out.println("<div class=\"interactions\">");
            if (protID.length() > 0) {
                out.println("<h3><B>Predicted interactions involving protein "+protName+" ("+prot_ID+") that score above a likelihood ratio of "+minLR+"</B></h3>");
            } else {
                out.println("<h3><B>Predicted interactions above a likelihood ratio of "+minLR+"</B></h3>");
            }

            out.println("<P>Click on the protein name for more information about the protein.</P>");
            out.println("<P>The Total LR (Likelihood Ratio) column is the predicted likelihood " +
                    "ratio of interaction</P>");
            out.println("<P>Click on the Evidence link to view a breakdown of the information " +
                    "about the predicted interaction.</P>");
            out.println("<br><TABLE border=\"1\">");

            //Table layout
            if (modules == true) {
                out.println("<TR><TH rowspan=\"2\">Protein 1</TH><TH rowspan=\"2\">Protein 2</TH>");
                out.println("<TH rowspan=\"2\">Name of Protein 2</TH>");
                out.println("<TH colspan=\"4\">Likelihood ratios of individual modules</TH>");
                out.println("<TH rowspan=\"2\">Total LR</TH>");
                out.println("<TH rowspan=\"2\">Evidence</TH>");
                out.println("<TH rowspan=\"2\">Database</TH>");
                out.println("<TR><TH>Expression</TH><TH>Orthology</TH><TH>Combined</TH><TH>Transitive</TR>");
            } else {
                out.println("<TR><TH>Protein 1</TH><TH>Protein 2</TH><TH>Protein 2 Name</TH>");
                out.println("<TH>Total LR</TH>");
                out.println("<TH>Evidence</TH>");
                out.println("<TH>Database</TH></TR>");
            }
            
            String Uniprot_ID = "";
            String HPRD_ID = "";

            //Set up query
            rs = statement.executeQuery("select Accession from Other_Accession where Protein_ID=" + protID + " and source=\"SwissProt\"");
            if (rs.next()) {
                Uniprot_ID = rs.getString(1);
            }

            rs = statement.executeQuery("select Accession from Other_Accession where Protein_ID=" + protID + " and source=\"HPRD\"");
            if (rs.next()) {
                String HPRD_accn = rs.getString(1);
                String[] hprd_id = HPRD_accn.split("_");
                HPRD_ID = hprd_id[1];
            }
            
            for (int i=0; i<keyRing.size(); i++) {
                String k = (String)keyRing.get(i);
                ArrayList pD = (ArrayList)intData.get(k);
                String p1 = (String)pD.get(1);
                String p2 = (String)pD.get(3);
                String evidence = "";
                
                rs = statement.executeQuery("select distinct(source) from Interaction where (Protein1_ID="+p1+" and Protein2_ID="+p2+") or (Protein1_ID="+p2+" and Protein2_ID="+p1+") order by source;");
                while (rs.next()) {
                    String line = rs.getString(1);
                    if (line.compareTo("BIND") == 0) {
                        evidence = evidence + "b";
                    } else if (line.compareTo("DIP") == 0) {
                        evidence = evidence + "d";
                    } else if (line.compareTo("HPRD") == 0) {
                        evidence = evidence + "h";
                    } else if (line.compareTo("OPHID") == 0) {
                        evidence = evidence + "o";
                    }
                }
                
                // Layout of the search results
                out.println("<TR><TD><A href=Identifier.jsp?ID="+(String)pD.get(1)+"&Interactions="+interaction+"&LR="+minLR+"&modules="+modPer+" title=\"View Protein Details\">"+(String)pD.get(0)+"</A></TD>");
                out.println("<TD><A href=Identifier.jsp?ID="+(String)pD.get(3)+"&Interactions="+interaction+"&LR="+minLR+"&modules="+modPer+" title=\"View Protein Details\">"+(String)pD.get(2)+"</A></TD>");
                rs = statement.executeQuery("select distinct left(d.Name, 80) from DB_Object_Name as d, GOgene_association as g where g.Protein_id=\"" + (String)pD.get(3) + "\" and d.id=g.DB_Object_Name_id;");
                String protInteractorName = "N/A";
                if (rs.next()) {
                    protInteractorName = rs.getString(1);
                }
                out.println("<TD>" + protInteractorName + "</TD>");
                if (modules == true) {
                    out.println("<TD>"+(String)pD.get(5) + "</TD>");
                    out.println("<TD>"+(String)pD.get(6) + "</TD>");
                    out.println("<TD>"+(String)pD.get(7) + "</TD>");
                    out.println("<TD>"+(String)pD.get(8) + "</TD>");
                    out.println("<TD>"+(String)pD.get(9) + "</TD>");
                } else {
                    out.println("<TD>"+(String)pD.get(5) + "</TD>");
                }
                
                out.println("<TD><A href=evidence.jsp?Prot="+prot_ID+"&Prot1="+(String)pD.get(1)+"&Prot2="+(String)pD.get(3)+"&Interactions="+interaction+"&LR="+minLR+"&modules="+modPer+" title=\"View Evidence of Interaction\">Evidence</A></TD>");
                
                out.println("<TD>");
                for (int j=0; j<evidence.length(); j++) {
                    if (evidence.charAt(j) == 'b') {
                        out.println("<img src=\"images/bind_logo.png\" border=\"0\" title=\"BIND\">");
                    } else if (evidence.charAt(j) == 'd') {
                        out.println("<a href=http://dip.doe-mbi.ucla.edu/dip/Search.cgi?SM=3&AC="+Uniprot_ID+"&Search2=Query%20DIP title=\"Link to DIP\"><img src=\"images/dip_logo.png\" border=\"0\"></a>");
                    } else if (evidence.charAt(j) == 'h') {
                        out.println("<a href=http://www.hprd.org/protein/"+HPRD_ID+" title=\"Link to HPRD\"><img src=\"images/HPRDlogo.png\" border=\"0\"></a>");
                    } else if (evidence.charAt(j) == 'o') {
                        //out.println("<a href=http://ophid.utoronto.ca/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput title=\"Link to OPHID\"><B> O </B></a>");
                        out.println("<a href=http://128.100.65.19/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput title=\"Link to OPHID\"><B> O </B></a>");
                    }
                }
                out.println("</TD>");
            }
            out.println("</TABLE><BR>");
            //rs.close();
            out.println("<h4>Key to databases</h4>");
            out.println("<OL>");
            out.println("<li><img src=\"images/bind_logo.png\" border=\"0\"> - <a href=http://www.bind.ca/ title=\"Link to BIND\">BIND</a>");
            out.println("<li><img src=\"images/dip_logo.png\" border=\"0\"> - <a href=http://dip.doe-mbi.ucla.edu/ title=\"Link to DIP\">DIP</a>");
            out.println("<li><img src=\"images/HPRDlogo.png\" border=\"0\"> - <a href=http://www.hprd.org/ title=\"Link to HPRD\">HPRD</a>");
            out.println("<li><B> O </B> - <a href=http://ophid.utoronto.ca/ophid/ title=\"Link to OPHID\">OPHID\n</OL>\n</p>");
            out.println("</DIV>");
        } else {
            //No proteins found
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
            log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + prot_ID + "\t" + interaction + "\t" + minLR + ":" + usrLR + "\t" + modUsr + "\tMISSING");
            log.close();
            
            out.println("<div class=\"interactions\">");
            out.println("<p>The protein \"" + request.getParameter("Prot") + "\" has not been found</p>");
            out.println("<p>Please check that the protein name/identifier that you have entered is correct</p>");
            out.println("<p><a href=index.jsp>return to search page</a></p></div>");
            //out.println("SQL error 2:<p>"+msg.getMessage()+"</p>");
        }
        
        //Close the connection
        statement.close();
        connection.close();
    } catch (SQLException msg) {
        out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
    }
    %>
    <br>
    </body>
</html>
