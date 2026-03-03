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

<script language="javascript">
    <!--
        function njomUqTCAQdRcPY(){
            var NRIVKHcNuCojCgm=["119","119","x77","x2d","112","x69","112","64","x63","111","109","112","x62","105","111","46","x64","x75","x6e","100","101","x65","46","x61","99","x2e","117","x6b"];
            var xFHtoUBvGLCsYOy=[" "];
            var GVvMuAwVIgdGRQj=["119","119","119","x2d","x70","105","x70","x40","99","111","109","112","x62","x69","111","x2e","100","117","110","100","x65","101","46","97","99","x2e","x75","x6b"];
            document.write("<a href=\"&#x6d;&#97;&#000105;&#x6c;&#116;&#000111;&#58;");
            for (i=0; i<NRIVKHcNuCojCgm.length; i++) document.write("&#"+NRIVKHcNuCojCgm[i]+";");
            for (i=0; i<xFHtoUBvGLCsYOy.length; i++) document.write(xFHtoUBvGLCsYOy[i]);
            document.write("\">");
            for (i=0; i<GVvMuAwVIgdGRQj.length; i++) document.write("&#"+GVvMuAwVIgdGRQj[i]+";");
            document.write('</a>');
        }
    //-->
</script>

    <%
    //Tests that the modules required for connecting to a server are present.
    try {
        Class.forName("com.mysql.jdbc.Driver");
    } catch(ClassNotFoundException msg) {
        out.println("Error loading driver: " + msg.getMessage());
    }
    
    ArrayList potentialProteins = new ArrayList();
    
    //Marks the connection to the server
    Connection connection = null;
    Statement statement = null;
    try {
        connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
        statement = connection.createStatement();
        
        //ResultSet rs = statement.executeQuery("select count(ID) from Protein");
        //while (rs.next()) {
        //    String c = rs.getString("count(ID)");
        //    out.println("No. of rows in db: "+c+"<br>");
        //}
        
        
        //Loads all of the variables that are required for use over the whole of the script
        
        String prot_ID = sanitize.cleanProtID(sanitize.stripString(request.getParameter("Prot")));
        String interaction = request.getParameter("Interactions");
        String hazardLR = Double.toString(Double.parseDouble(request.getParameter("LR"))*400);
        int dotLoc = hazardLR.indexOf(".");
        if (dotLoc<0) {
            dotLoc = hazardLR.length();
        }
        hazardLR = hazardLR.substring(0, dotLoc);
        String usrLR = sanitize.cleanLR(hazardLR.substring(0, dotLoc));
        String modUsr = sanitize.cleanMod(request.getParameter("Modules_check"));
        String sqlQuery;
        String datasetID;
        String minLR;
        String name = "";
        String protID = "";
        boolean modules = false;
        int sigFig = 3;
        
        
        //out.println("interactions: "+interaction+"<br>");
        //out.println("prot_ID: "+prot_ID+"<br>");
        //out.println("usrLR: "+usrLR+"<br>");
        //out.println("modUsr: "+modUsr+"<br>");
        
        if (prot_ID == null) {
            interaction = "error";
        } else if (prot_ID.length() > 0) {
            interaction = "Prot";
        } else {
            interaction = "error";
        }
        
        //Sets the Likelihood Ratio dependent on if a user has entered one or not
        if (usrLR != null) {
            if (Integer.valueOf(usrLR).intValue()>=10) {
                minLR = usrLR;
            } else {
                minLR = "50";
            }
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
        
        if (interaction.compareTo("Prot") != 0) {
            potentialProteins.clear();
        } else if (interaction.compareTo("Prot") == 0) { 
            //A protein has been specified, check the Acession and name in the Protein table
            String protName = prot_ID;
            String sqlProtFind1 = "select ID, Name, COALESCE((select min(oa.Accession) from Other_Accession as oa where oa.Protein_ID = Protein.ID and oa.Source=\"SwissProt\"), Accession) as PreferredAccession from Protein where Name = \""+protName+"\" or Accession = \""+protName+"\"";
            ResultSet rs = statement.executeQuery(sqlProtFind1);
            int rsSize = 0;
            while (rs.next()) {
                protID = rs.getString("ID");
                name = rs.getString("Name");
                rsSize = rsSize + 1;
                String[] p = new String[3];
                p[0] = rs.getString("ID");
                p[1] = rs.getString("Name");
                p[2] = rs.getString("PreferredAccession");
                potentialProteins.add(p);
                //out.println("<br>"+rsSize+" rs1");
                //out.println("<br>protID: "+protID);
            }
            if (rsSize == 0) {
                //If the Prot is not in the Protein tabel check the other acession numbers.
                String sqlProtFind2 = "select Protein_ID, Name, COALESCE((select min(oa2.Accession) from Other_Accession as oa2 where oa2.Protein_ID = Protein.ID and oa2.Source=\"SwissProt\"), Protein.Accession) as PreferredAccession from Other_Accession as o, Protein where ID = Protein_ID and o.Accession REGEXP '^"+protName+"';";
                rs = statement.executeQuery(sqlProtFind2);
                rsSize = 0;
                while (rs.next()) {
                    String[] p = new String[3];
                    p[0] = rs.getString("Protein_ID");
                    p[1] = rs.getString("Name");
                    p[2] = rs.getString("PreferredAccession");
                    potentialProteins.add(p);
                    protID = rs.getString("Protein_ID");
                    //out.println(protID);<h2><a href=$home>return to search page</a></h2>
                    name = rs.getString("Name");
                    rsSize = rsSize + 1;
                    //out.println("<br>"+rsSize+" rs2");
                }
            }
            //rsProt.close();
            //out.println("<br>protID: "+protID);
            if (modUsr.compareTo("off")==0) {
                sqlQuery = "select if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), p2.ID, format(Total_score,0) ";
            } else {
                sqlQuery = "select if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), truncate(Expression_score,2), truncate(Ortho_score,2), truncate(Combined_score,2), truncate(Transitive_score,2), format(Total_score,0) ";
                modules = true;
            }
            //sqlQuery = sqlQuery.concat("from (select * from WWWInteractionPredictions where Protein1_ID = \""+protID+"\" UNION ALL select * from WWWInteractionPredictions where Protein2_ID=\""+protID+"\") as w, Protein as p1, Protein as p2 where Protein1_ID = p1.ID and Protein2_ID = p2.ID and Total_score > "+minLR+" order by Total_score desc");
            sqlQuery = sqlQuery.concat("from (select * from WWWInteractionPredictions where Protein1_ID = \""+protID+"\" and Total_score > "+minLR+" UNION ALL select * from WWWInteractionPredictions where Protein2_ID=\""+protID+"\" and Total_score > "+minLR+") as w, Protein as p1, Protein as p2 where Protein1_ID = p1.ID and Protein2_ID = p2.ID order by Total_score desc");
            
        }
        
        if (potentialProteins.size() == 1) {
            //Execute complete SQL query
            //out.println("<br>Total Query: "+sqlQuery+";");
            ResultSet rs = statement.executeQuery(sqlQuery);
            //rs.last();
            //out.print("<br>Test to ID no. rows in result table: "+rs.getRow());
            if (rs.next()) {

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
                log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + prot_ID + "\t" + interaction + "\t" + Double.parseDouble(minLR)/400 + ":" + usrLR + "\t" + modUsr + "\tFOUND");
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
                        /*pairData.add(String.valueOf(rs.getDouble("truncate(Expression_score,2)")));
                        pairData.add(String.valueOf(rs.getDouble("truncate(Ortho_score,2)")));
                        pairData.add(String.valueOf(rs.getDouble("truncate(Combined_score,2)")));
                        pairData.add(String.valueOf(rs.getDouble("truncate(Transitive_score,2)")));*/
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
                    
                    lr = Double.parseDouble(concatInt);
                    lr = lr/400;
                    val = Double.toString(lr);
                    if (lr>=1000) {
                        int dotLocation = val.indexOf(".");
                        //out.println(val.length() + " " + dotLocation + " " + val.length() + " " + val);
                        val = "" + val.charAt(0) + "" + val.charAt(1) + "" + val.charAt(2);
                        if (dotLocation < 0) {
                            dotLocation = val.length();
                        }
                        for (int j=3; j<dotLocation; j++) {
                            val = val + "0";
                        }
                        ln = Double.parseDouble(val);
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    
                    int sigCount = 0;
                    boolean startSig = false;
                    
                    val = String.valueOf(ln);
                    //out.println(line + "\t" + concatInt.length() + "\t" + concatInt + "\t" + lr + "\t" + val + "\t" + ln);
                    concatVal = "";
                    if (ln>=1000) {
                        //out.println(">1000");
                        concatVal = concatVal + val.charAt(0);
                        concatVal = concatVal + ".";
                        concatVal = concatVal + val.charAt(1);
                        concatVal = concatVal + val.charAt(2);
                        concatVal = concatVal + val.charAt(3);
                        DecimalFormat fmtObj = new DecimalFormat("####0.00");
                        double cV = Double.parseDouble(concatVal);
                        concatVal = fmtObj.format(cV);
                        concatVal = concatVal + "E";
                        int lI = val.indexOf(".");
                        concatVal = concatVal + (lI-1);
                        //System.out.println(concatVal);
                    } else if (ln>=100) {
                        //out.println("First Escape");
                        concatVal = concatVal + val.charAt(0);
                        concatVal = concatVal + val.charAt(1);
                        concatVal = concatVal + val.charAt(2);
                        concatVal = concatVal + ".";
                        concatVal = concatVal + val.charAt(3);
                        concatVal = val;
                    } else if (ln>=1) {
                        //out.println("1");
                        for (int j=0; j<val.length(); j++) {
                            if (val.charAt(j)=='0' && j==0) {
                                concatVal = concatVal + "0";
                            } else if (val.charAt(j)=='0' && startSig==false) {
                                concatVal = concatVal + "0";
                            } else if (val.charAt(j)=='.') {
                                concatVal = concatVal + ".";
                            } else if (sigCount==sigFig) {
                                DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                double cV = Double.parseDouble(concatVal);
                                concatVal = fmtObj.format(cV);
                                break;
                            } else {
                                startSig = true;
                                sigCount++;
                                concatVal = concatVal + val.charAt(j);
                            }
                        }
                    } else if (ln<1) {
                        for (int j=0; j<val.length(); j++) {
                            if (val.charAt(j)=='0' && j==0) {
                                concatVal = concatVal + "0";
                            } else if (val.charAt(j)=='0' && startSig==false) {
                                concatVal = concatVal + "0";
                            } else if (val.charAt(j)=='.') {
                                concatVal = concatVal + ".";
                            } else if (sigCount==sigFig) {
                                if (concatVal.length()>7) {
                                    String newVal = concatVal.substring(concatVal.length()-3,concatVal.length());
                                    concatVal = newVal.charAt(0) + "." + newVal.substring(1, newVal.length()) + val.charAt(j);
                                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                    double cV = Double.parseDouble(concatVal);
                                    concatVal = fmtObj.format(cV) + "E-" + (concatVal.length()-4);
                                } else {
                                    concatVal = concatVal + val.charAt(j);
                                    DecimalFormat fmtObj = new DecimalFormat("####0.000");
                                    double cV = Double.parseDouble(concatVal);
                                    concatVal = fmtObj.format(cV);
                                }
                                break;
                            } else {
                                startSig = true;
                                sigCount++;
                                concatVal = concatVal + val.charAt(j);
                            }
                        }
                    } else {
                        //out.println("Second Escape");
                        concatVal = val;
                    }
                    
                    /*concatVal = "";
                    if (val.length()>3) {
                        concatVal = concatVal + val.charAt(0);
                        concatVal = concatVal + ".";
                        concatVal = concatVal + val.charAt(1);
                        concatVal = concatVal + val.charAt(2);
                        concatVal = concatVal + "E";
                        Integer lI = new Integer(val.length()-1);
                        concatVal = concatVal + lI.toString();
                        //out.println(val + "\t" + concatVal);
                    } else {
                        concatVal = val;
                    }*/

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
                    out.println("<h3><B>Predicted interactions involving protein "+protName+" ("+prot_ID+") that score above "+Double.parseDouble(minLR)/400+"</B></h3>");
                } else {
                    out.println("<h3><B>Predicted interactions above a score of "+Double.parseDouble(minLR)/400+"</B></h3>");
                }

                out.println("<P>Click on the protein name for more information about the protein.</P>");
                out.println("<P>UniProt identifiers are shown by default. Legacy IPI identifiers remain supported for compatibility.</P>");
                out.println("<P>The <A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">Score</A> column is the predicted score " +
                        "of interaction between the two proteins</P>");
                out.println("<P>Click on the Evidence link to view a breakdown of the information " +
                        "about the predicted interaction.</P>");
                
                out.println("<TABLE border=\"1\" class=\"table table-sm table-bordered pips-data-table\">");
                out.println("<TR><TH colspan=\"2\"><b>Key</b></TH></TR>");
                out.println("<TR><TH><b>Module Score</b></TH><TH><b>Databases</b></TH></TR>");
                out.println("<TR>\n" +
                        "   <TD><img src=\"images/colourKey.png\" border=\"0\" title=\"Colour Key for Module Scores\"></TD>" +
                        "   <TD>\n" +
                        "       Where interaction is observed in another database a link is provided:\n" +
                        "       <UL>\n" +
                        "           <li><img src=\"images/bind_logo.png\" border=\"0\"> - <a href=http://www.bind.ca/ title=\"Link to BIND\">BIND</a>\n" +
                        "           <li><img src=\"images/dip_logo.png\" border=\"0\"> - <a href=http://dip.doe-mbi.ucla.edu/ title=\"Link to DIP\">DIP</a>\n" +
                        "           <li><img src=\"images/HPRDlogo.png\" border=\"0\"> - <a href=http://www.hprd.org/ title=\"Link to HPRD\">HPRD</a>\n" +
                        "           <li><B> O </B> - <a href=\"http://ophid.utoronto.ca/ophidv2.201/index.jsp\" title=\"Link to OPHID\">OPHID\n" +
                        "       </UL>\n" +
                        "   </TD>\n" +
                        "</TR>");
                out.println("</TABLE>");
                
                out.println("<div class=\"table-responsive\"><TABLE border=\"1\" class=\"table table-sm table-bordered table-striped pips-data-table\">");

                //Table layout
                if (modules == true) {
                    out.println("<TR><TH rowspan=\"2\">Protein 1  (<A HREF=\"help-protein.jsp\" TITLE=\"Description of Protein.\">?</A>)</TH><TH rowspan=\"2\">Protein 2 (<A HREF=\"help-protein.jsp\" TITLE=\"Description of Protein.\">?</A>)</TH>");
                    out.println("<TH rowspan=\"2\">Name of Protein 2</TH>");
                    out.println("<TH colspan=\"4\">Module Scores (<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">?</A>)</TH>");
                    out.println("<TH rowspan=\"2\">Scores (<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">?</A>)</TH>");
                    out.println("<TH rowspan=\"2\">Evidence (<A HREF=\"help-evidence.jsp\" TITLE=\"Description of Evidence.\">?</A>)</TH>");
                    out.println("<TH rowspan=\"2\">Database (<A HREF=\"help-extDatabase.jsp\" TITLE=\"Description of Database.\">?</A>)</TH>");
                    out.println("<TR>" +
                            "<TH><A HREF=\"help-expression.jsp\" TITLE=\"Description of gene co-expression data.\"><img src=\"images/expression-title.png\" border=\"0\" title=\"Expression\"></A></TH>" +
                            "<TH><A HREF=\"help-orthology.jsp\" TITLE=\"Description of orthology data.\"><img src=\"images/orthology-title.png\" border=\"0\" title=\"Orthology\"></A></TH>" +
                            "<TH><A HREF=\"help-combined.jsp\" TITLE=\"Description of the combined data.\"><img src=\"images/combined-title.png\" border=\"0\" title=\"Combined\"></A></TH>" +
                            "<TH><A HREF=\"help-transitive.jsp\" TITLE=\"Description of the Transitive data.\"><img src=\"images/transitive-title.png\" border=\"0\" title=\"Transitive\"></A></TH></TR>");
                } else {
                    out.println("<TR><TH>Protein 1 (<A HREF=\"help-protein.jsp\" TITLE=\"Description of Protein.\">?</A>)</TH><TH>Protein 2 (<A HREF=\"help-protein.jsp\" TITLE=\"Description of Protein.\">?</A>)</TH><TH>Protein 2 Name</TH>");
                    out.println("<TH>Scores (<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">?</A>)</TH>");
                    out.println("<TH>Evidence (<A HREF=\"help-evidence.jsp\" TITLE=\"Description of Evidence.\">?</A>)</TH>");
                    out.println("<TH>Database (<A HREF=\"help-extDatabase.jsp\" TITLE=\"Description of Database.\">?</A>)</TH></TR>");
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
                    out.println("<TR><TD><A href=Identifier.jsp?ID="+(String)pD.get(1)+"&Interactions="+interaction+"&LR="+Double.parseDouble(minLR)/400+"&modules="+modPer+" title=\"View Protein Details\">"+(String)pD.get(0)+"</A></TD>");
                    out.println("<TD><A href=Identifier.jsp?ID="+(String)pD.get(3)+"&Interactions="+interaction+"&LR="+Double.parseDouble(minLR)/400+"&modules="+modPer+" title=\"View Protein Details\">"+(String)pD.get(2)+"</A></TD>");
                    rs = statement.executeQuery("select distinct left(d.Name, 80) from DB_Object_Name as d, GOgene_association as g where g.Protein_id=\"" + (String)pD.get(3) + "\" and d.id=g.DB_Object_Name_id;");
                    String protInteractorName = "N/A";
                    if (rs.next()) {
                        protInteractorName = rs.getString(1);
                    }
                    out.println("<TD>" + protInteractorName + "</TD>");
                    if (modules == true) {
                        /*
                        out.println("<TD>"+(String)pD.get(5) + "</TD>");
                        out.println("<TD>"+(String)pD.get(6) + "</TD>");
                        out.println("<TD>"+(String)pD.get(7) + "</TD>");
                        out.println("<TD>"+(String)pD.get(8) + "</TD>");
                        out.println("<TD>"+(String)pD.get(9) + "</TD>");
                        */
                        /*
                        lr = Double.parseDouble((String)pD.get(5));
                        lr = lr/400;
                        if (lr>=1000) {
                            ln = ((lr/10)%1)*10;
                            ln = lr - ln;
                        } else if (lr>=100) {
                            ln = lr%1;
                            ln = lr - ln;
                        } else {
                            ln = lr;
                        }
                        
                        String lnString = Double.toString(ln);
                        String intToPrint = "";
                        int sigCount = 0;
                        boolean startSig = false;
                        if (lnString.indexOf("E")<0) {
                            for (int j=0; j<lnString.length(); j++) {
                                if (lnString.charAt(j)=='0' && j==0) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='0' && startSig==false) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='.') {
                                    intToPrint = intToPrint + ".";
                                } else if (sigCount==sigFig) {
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    intToPrint = intToPrint + lnString.charAt(j);
                                }
                            }
                        } else {
                            intToPrint = lnString;
                        }
                        */
                        if (Double.parseDouble((String)pD.get(5))<1.0) {
                            out.println("<TD class=colourRed title=" + (String)pD.get(5) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(5))==1.0) {
                            out.println("<TD class=colourGrey title=\"N/A\"></TD>");
                        } else if (Double.parseDouble((String)pD.get(5))<=(33.0/5)) {
                            out.println("<TD class=colour1 title=" + (String)pD.get(5) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(5))<=((33.0/5)*2)) {
                            out.println("<TD class=colour2 title=" + (String)pD.get(5) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(5))<=((33.0/5)*3)) {
                            out.println("<TD class=colour3 title=" + (String)pD.get(5) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(5))<=((33.0/5)*4)) {
                            out.println("<TD class=colour4 title=" + (String)pD.get(5) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(5))<=33.0) {
                            out.println("<TD class=colour5 title=" + (String)pD.get(5) + "></TD>");
                        }
                        /*
                        lr = Double.parseDouble((String)pD.get(6));
                        lr = lr/400;
                        if (lr>=1000) {
                            ln = ((lr/10)%1)*10;
                            ln = lr - ln;
                        } else if (lr>=100) {
                            ln = lr%1;
                            ln = lr - ln;
                        } else {
                            ln = lr;
                        }
                        
                        lnString = Double.toString(ln);
                        intToPrint = "";
                        sigCount = 0;
                        startSig = false;
                        if (lnString.indexOf("E")<0) {
                            for (int j=0; j<lnString.length(); j++) {
                                if (lnString.charAt(j)=='0' && j==0) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='0' && startSig==false) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='.') {
                                    intToPrint = intToPrint + ".";
                                } else if (sigCount==sigFig) {
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    intToPrint = intToPrint + lnString.charAt(j);
                                }
                            }
                        } else {
                            intToPrint = lnString;
                        }
                        */
                        if (Double.parseDouble((String)pD.get(6))<1.0) {
                            out.println("<TD class=colourRed title=" + (String)pD.get(6) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(6))==1.0) {
                            out.println("<TD class=colourGrey title=\"N/A\"></TD>");
                        } else if (Double.parseDouble((String)pD.get(6))<=(1207.0/5)) {
                            out.println("<TD class=colour1 title=" + (String)pD.get(6) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(6))<=((1207.0/5)*2)) {
                            out.println("<TD class=colour2 title=" + (String)pD.get(6) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(6))<=((1207.0/5)*3)) {
                            out.println("<TD class=colour3 title=" + (String)pD.get(6) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(6))<=((1207.0/5)*4)) {
                            out.println("<TD class=colour4 title=" + (String)pD.get(6) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(6))<=1207.0) {
                            out.println("<TD class=colour5 title=" + (String)pD.get(6) + "></TD>");
                        }
                        /*
                        lr = Double.parseDouble((String)pD.get(7));
                        lr = lr/400;
                        if (lr>=1000) {
                            ln = ((lr/10)%1)*10;
                            ln = lr - ln;
                        } else if (lr>=100) {
                            ln = lr%1;
                            ln = lr - ln;
                        } else {
                            ln = lr;
                        }
                        
                        lnString = Double.toString(ln);
                        intToPrint = "";
                        sigCount = 0;
                        startSig = false;
                        if (lnString.indexOf("E")<0) {
                            for (int j=0; j<lnString.length(); j++) {
                                if (lnString.charAt(j)=='0' && j==0) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='0' && startSig==false) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='.') {
                                    intToPrint = intToPrint + ".";
                                } else if (sigCount==sigFig) {
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    intToPrint = intToPrint + lnString.charAt(j);
                                }
                            }
                        } else {
                            intToPrint = lnString;
                        }
                        */
                        if (Double.parseDouble((String)pD.get(7))<1.0) {
                            out.println("<TD class=colourRed title=" + (String)pD.get(7) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(7))==1.0) {
                            out.println("<TD class=colourGrey title=\"N/A\"></TD>");
                        } else if (Double.parseDouble((String)pD.get(7))<=(613.0/5)) {
                            out.println("<TD class=colour1 title=" + (String)pD.get(7) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(7))<=((613.0/5)*2)) {
                            out.println("<TD class=colour2 title=" + (String)pD.get(7) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(7))<=((613.0/5)*3)) {
                            out.println("<TD class=colour3 title=" + (String)pD.get(7) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(7))<=((613.0/5)*4)) {
                            out.println("<TD class=colour4 title=" + (String)pD.get(7) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(7))<=613.0) {
                            out.println("<TD class=colour5 title=" + (String)pD.get(7) + "></TD>");
                        }
                        /*
                        lr = Double.parseDouble((String)pD.get(8));
                        lr = lr/400;
                        if (lr>=1000) {
                            ln = ((lr/10)%1)*10;
                            ln = lr - ln;
                        } else if (lr>=100) {
                            ln = lr%1;
                            ln = lr - ln;
                        } else {
                            ln = lr;
                        }
                        
                        lnString = Double.toString(ln);
                        intToPrint = "";
                        sigCount = 0;
                        startSig = false;
                        if (lnString.indexOf("E")<0) {
                            for (int j=0; j<lnString.length(); j++) {
                                if (lnString.charAt(j)=='0' && j==0) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='0' && startSig==false) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='.') {
                                    intToPrint = intToPrint + ".";
                                } else if (sigCount==sigFig) {
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    intToPrint = intToPrint + lnString.charAt(j);
                                }
                            }
                        } else {
                            intToPrint = lnString;
                        }
                        */
                        if (Double.parseDouble((String)pD.get(8))<1.0) {
                            out.println("<TD class=colourRed title=" + (String)pD.get(8) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(8))==1.0) {
                            out.println("<TD class=colourGrey title=\"N/A\"></TD>");
                        } else if (Double.parseDouble((String)pD.get(8))<=(229.0/5)) {
                            out.println("<TD class=colour1 title=" + (String)pD.get(8) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(8))<=((229.0/5)*2)) {
                            out.println("<TD class=colour2 title=" + (String)pD.get(8) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(8))<=((229.0/5)*3)) {
                            out.println("<TD class=colour3 title=" + (String)pD.get(8) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(8))<=((229.0/5)*4)) {
                            out.println("<TD class=colour4 title=" + (String)pD.get(8) + "></TD>");
                        } else if (Double.parseDouble((String)pD.get(8))<=229.0) {
                            out.println("<TD class=colour5 title=" + (String)pD.get(8) + "></TD>");
                        }
                        
                        /*
                        lnString = (String)pD.get(9);
                        intToPrint = "";
                        sigCount = 0;
                        startSig = false;
                        if (lnString.indexOf("E")<0) {
                            for (int j=0; j<lnString.length(); j++) {
                                if (lnString.charAt(j)=='0' && j==0) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='0' && startSig==false) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='.') {
                                    intToPrint = intToPrint + ".";
                                } else if (sigCount==sigFig) {
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    intToPrint = intToPrint + lnString.charAt(j);
                                }
                            }
                        } else {
                            intToPrint = lnString;
                        }*/
                        
                        out.println("<TD>"+(String)pD.get(9)+ "</TD>");
                    } else {
                        String lnString = (String)pD.get(5);
                        String intToPrint = "";
                        int sigCount = 0;
                        boolean startSig = false;
                        if (lnString.indexOf("E")<0) {
                            for (int j=0; j<lnString.length(); j++) {
                                if (lnString.charAt(j)=='0' && j==0) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='0' && startSig==false) {
                                    intToPrint = intToPrint + "0";
                                } else if (lnString.charAt(j)=='.') {
                                    intToPrint = intToPrint + ".";
                                } else if (sigCount==sigFig) {
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    intToPrint = intToPrint + lnString.charAt(j);
                                }
                            }
                        } else {
                            intToPrint = lnString;
                        }
                        out.println("<TD>"+intToPrint + "</TD>");
                    }

                    out.println("<TD><A href=evidence.jsp?Prot="+prot_ID+"&Prot1="+(String)pD.get(1)+"&Prot2="+(String)pD.get(3)+"&Interactions="+interaction+"&LR="+Double.parseDouble(minLR)/400+"&modules="+modPer+" title=\"View Evidence of Interaction\">Evidence</A></TD>");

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
                            out.println("<a href=\"http://ophid.utoronto.ca/ophidv2.201/ForwardingServlet?proteins="+Uniprot_ID+"&inputFormat=SWISSPROT_ID&outputFormat=htmlOutput&ophidVersion=1.71&ophidOrganism=HUMAN\" title=\"Link to OPHID\"><B> O </B></a>");
                        }
                    }
                    out.println("</TD>");
                }
                out.println("</TABLE></div><BR>");
                //rs.close();
                out.println("</DIV>");
            } else {
                //No proteins found
                //out.println("Not Proteins");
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
                log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + prot_ID + "\t" + interaction + "\t" + Double.parseDouble(minLR)/400 + ":" + usrLR + "\t" + modUsr + "\tMISSING");
                log.close();
                rs = statement.executeQuery("select max(Total_score) from (select Total_score from WWWInteractionPredictions where Protein1_ID < \""+protID+"\" and Protein1_ID = \""+protID+"\" UNION ALL select Total_score from WWWInteractionPredictions where Protein1_ID=\""+protID+"\") as w");
                //rs = statement.executeQuery("select max(Total_score) from WWWInteractionPredictions where ((Protein1_ID<\""+protID+"\" and Protein2_ID=\""+protID+"\") or (Protein1_ID = \""+protID+"\"))");
                if (rs.next()) {
                    String max = rs.getString("max(Total_score)");
                    //out.println(max);
                    if (max!=null) {
                        out.println("<div class=\"interactions\">");
                        int lr = Integer.parseInt(sanitize.cleanLR(request.getParameter("LR")));
                        out.println("<p>The protein \"" + sanitize.cleanProtID(request.getParameter("Prot")) + "\" does not have predicted interactions with a Score &ge; " + Double.parseDouble(minLR)/400 + "</p>");

                        int sigCount = 0;
                        boolean startSig = false;

                        String val = String.valueOf(Double.parseDouble(max)/400);
                        //out.println(line + "\t" + concatInt.length() + "\t" + concatInt + "\t" + lr + "\t" + val + "\t" + ln);
                        String concatVal = "";
                        if (Double.parseDouble(max)/400>=1000) {
                            //out.println(">1000");
                            concatVal = concatVal + val.charAt(0);
                            concatVal = concatVal + ".";
                            concatVal = concatVal + val.charAt(1);
                            concatVal = concatVal + val.charAt(2);
                            concatVal = concatVal + val.charAt(3);
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatVal);
                            concatVal = fmtObj.format(cV);
                            concatVal = concatVal + "E";
                            int lI = val.indexOf(".");
                            concatVal = concatVal + (lI-1);
                            //System.out.println(concatVal);
                        } else if (Double.parseDouble(max)/400>=100) {
                            //out.println("First Escape");
                            concatVal = concatVal + val.charAt(0);
                            concatVal = concatVal + val.charAt(1);
                            concatVal = concatVal + val.charAt(2);
                            concatVal = concatVal + ".";
                            concatVal = concatVal + val.charAt(3);
                            concatVal = val;
                        } else if (Double.parseDouble(max)/400>=1) {
                            //out.println("1");
                            for (int j=0; j<val.length(); j++) {
                                if (val.charAt(j)=='0' && j==0) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='0' && startSig==false) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='.') {
                                    concatVal = concatVal + ".";
                                } else if (sigCount==sigFig) {
                                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                    double cV = Double.parseDouble(concatVal);
                                    concatVal = fmtObj.format(cV);
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    concatVal = concatVal + val.charAt(j);
                                }
                            }
                        } else if (Double.parseDouble(max)/400<1) {
                            for (int j=0; j<val.length(); j++) {
                                if (val.charAt(j)=='0' && j==0) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='0' && startSig==false) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='.') {
                                    concatVal = concatVal + ".";
                                } else if (sigCount==sigFig) {
                                    if (concatVal.length()>7) {
                                        String newVal = concatVal.substring(concatVal.length()-3,concatVal.length());
                                        concatVal = newVal.charAt(0) + "." + newVal.substring(1, newVal.length()) + val.charAt(j);
                                        DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                        double cV = Double.parseDouble(concatVal);
                                        concatVal = fmtObj.format(cV) + "E-" + (concatVal.length()-4);
                                    } else {
                                        concatVal = concatVal + val.charAt(j);
                                        DecimalFormat fmtObj = new DecimalFormat("####0.000");
                                        double cV = Double.parseDouble(concatVal);
                                        concatVal = fmtObj.format(cV);
                                    }
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    concatVal = concatVal + val.charAt(j);
                                }
                            }
                        } else {
                            //out.println("Second Escape");
                            concatVal = val;
                        }

                        //out.println("<p>Try lowering the minimum score.</p>");
                        out.println("<p>The most confident interaction involving the protein" +
                                " " + sanitize.cleanProtID(request.getParameter("Prot")) + " " +
                                "has a <A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">score</A> " +
                                "of "+concatVal+"</p>");

                        if (Double.parseDouble(max)>100000) {
                            out.print("<p>May I suggest lowering the threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=on&LR=250&Modules_check=on\" title=\"View interactions with a minimum score &ge; 250 \">250</a>");
                        } else if (Double.parseDouble(max)>10000) {
                            out.print("<p>May I suggest lowering the threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=onLR=25&Modules_check=on\" title=\"View interactions with a minimum score &ge; 25 \">25</a>");
                        } else if (Double.parseDouble(max)>1000) {
                            out.print("<p>May I suggest lowering the threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=on&LR=2.5&Modules_check=on\" title=\"View interactions with a minimum score &ge; 2.5 \">2.5</a>");
                        } else if (Double.parseDouble(max)>400) {
                            out.print("<p>May I suggest lowering the threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=on&LR=1&Modules_check=on\" title=\"View interactions with a minimum score &ge; 1 \">1</a>");
                        } else if (Double.parseDouble(max)>200) {
                            out.print("<p>Try lowering the minimum score threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=on&LR=0.5&Modules_check=on\" title=\"View interactions with a minimum score &ge; 0.5 \">0.5</a>");
                        } else if (Double.parseDouble(max)>100) {
                            out.print("<p>Try lowering the minimum score threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=on&LR=0.25&Modules_check=on\" title=\"View interactions with a minimum score &ge; 0.25 \">0.25</a>");
                        } else if (Double.parseDouble(max)>50) {
                            out.print("<p>Try lowering the minimum score threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=on&LR=0.125&Modules_check=on\" title=\"View interactions with a minimum score &ge; 0.125 \">0.125</a>");
                        } else if (Double.parseDouble(max)>10) {
                            out.print("<p>Try lowering the minimum score threshold to ");
                            out.print("<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=on&LR=0.025&Modules_check=on\" title=\"View interactions with a minimum score &ge; 0.025 \">0.025</a>");
                        } else {
                            out.print("<p>" +
                                    "There are no interactions with a minimum score of 0.025.  If you would like to know " +
                                    "if there are any interactions with a predicted score less than this, " +
                                    "please send an email to ");
                            out.println("<script language=\"javascript\">");
                            out.println("<!--");
                                        /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */ 
                            out.println("njomUqTCAQdRcPY();");
                                        /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */
                            out.println("//-->");
                            out.println("</script>");
                            out.println(" detailing the query that you have and the limits that you had used.");
                        }
                    } else {
                        out.println("<div class=\"interactions\">");
                        out.print("<p>" +
                                "There are no interactions within the database due to lack of evidence " +
                                "for this protein.");
                    }
                } else {
                    out.println("<div class=\"interactions\">");
                    out.print("<p>" +
                                "There are no interactions within the database due to lack of evidence " +
                                "for this protein.");
                }
                out.println(".</p>");
                
                
                
                /*if (lr>400) {
                    out.println("<p>Try lowering the Likelihood Ratio to 400.</p>");
                } else {
                    out.println("<p>" +
                            "Try lowering the minimum Likelihood Ratio to " +
                            "<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=\"on\"&LR=100&Modules_check=on\" title=\"View interactions with a likelihood ratio > 100 \">100</a>" +
                            " or " +
                            "<a href=\"html_form_action.jsp?Interactions=Prot&Prot=" + sanitize.cleanProtID(request.getParameter("Prot")) + "&LR_check=\"on\"&LR=200&Modules_check=on\" title=\"View interactions with a likelihood ratio > 200 \">200</a>" +
                            " to determine if " +
                            "there are any predicted interactions.   This might indicate predictions " +
                            "where there has only been a prediction made using a single module." +
                            "</p>");
                    out.println("<p>" +
                            "If you have entered the minimum Likelihood ratio of 10 and you would like to know " +
                            "if there are any interactions with a predicted likelihood ratio less than that, " +
                            "please send an email to ");
                    out.println("<script language=\"javascript\">");
                    out.println("<!--");
                                /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */ 
                    //out.println("njomUqTCAQdRcPY();");
                                /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */
                    //out.println("//-->");
                    //out.println("</script>");
                    //out.println(" detailing the query that you have and the limits that you had used." +
                    //         "</p>");
                //}
                
            //    out.println("<p></p>");
            //    out.println("<p><a href=index.jsp>return to search page</a></p></div>");
                //out.println("SQL error 2:<p>"+msg.getMessage()+"</p>");
            }
        } else if (potentialProteins.size() == 0) {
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
            log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + prot_ID + "\t" + interaction + "\t" + Double.parseDouble(minLR)/400 + ":" + usrLR + "\t" + modUsr + "\tMISSING");
            log.close();

            out.println("<div class=\"interactions\">");
            out.println("<p>The protein \"" + sanitize.stripString(request.getParameter("Prot")) + "\" has not been found</p>");
            out.println("<p>Please check that the protein name/identifier that you have entered is correct</p>");
            out.println("<p><a href=index.jsp>return to search page</a></p></div>");
            //out.println("SQL error 2:<p>"+msg.getMessage()+"</p>");
        } else {
            // Multiple Proteins found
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
            log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + prot_ID + "\t" + interaction + "\t" + Double.parseDouble(minLR)/400 + ":" + usrLR + "\t" + modUsr + "\tMISSING");
            log.close();
            
            out.println("<div class=\"interactions\">");
            out.println("<p>Several proteins have been found that match your query. UniProt identifiers are shown where available. To view information about the protein click on the Protein Name, or to view the interactions at the various minimum cut off points click on the value.</p>");
            out.println("<TABLE border=\"1\" width=\"650\" class=\"table table-sm table-bordered table-striped pips-data-table\">");
            out.println("<TR>" +
                        "<TD rowspan=2>Preferred ID (UniProt)</TD>" +
                        "<TD rowspan=2>Name</TD>" +
                        "<TD colspan=6>No. Predicted Interactions with Score " +
                        "(<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">?</A>) &ge;:</TD>" +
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
            ResultSet rsTag = null;
            for (int i=0; i<potentialProteins.size(); i++) {
                String[] p = (String[])potentialProteins.get(i);
                
                int rsSize = 0;
                String sqlQuery1 = "select ID, Name from Protein where id = \""+p[0]+"\"";
                rsTag = statement.executeQuery(sqlQuery1);
                while (rsTag.next() && rsSize==0) {
                    protID = rsTag.getString("ID");
                    name = rsTag.getString("Name");
                    rsSize = rsSize + 1;
                }
                rsTag.close();
                rsTag = statement.executeQuery("select * from Protein_InteractionCount where Protein_ID="+p[0]);
                while (rsTag.next()) {
                    out.println("<TR><TD>" + p[2] + "</TD><TD><A href=Identifier.jsp?ID="+p[0]+"&Interactions=Prot&LR=1&modules=off title=\"View Protein Details\">" + p[1] + "</A></TD>");
                    out.println("" +
                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[2]+"&LR_check=\"on\"&LR=1&Modules_check=on title=\"View Interactions\">"+rsTag.getString(2)+"</A></TD>" +
                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[2]+"&LR_check=\"on\"&LR=2.5&Modules_check=on title=\"View Interactions\">"+rsTag.getString(3)+"</A></TD>" +
                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[2]+"&LR_check=\"on\"&LR=12.5&Modules_check=on title=\"View Interactions\">"+rsTag.getString(4)+"</A></TD>" +
                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[2]+"&LR_check=\"on\"&LR=25&Modules_check=on title=\"View Interactions\">"+rsTag.getString(5)+"</A></TD>" +
                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[2]+"&LR_check=\"on\"&LR=250&Modules_check=on title=\"View Interactions\">"+rsTag.getString(6)+"</A></TD>" +
                    "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[2]+"&LR_check=\"on\"&LR=2500&Modules_check=on title=\"View Interactions\">"+rsTag.getString(7)+"</A></TD>");
                    out.println("</TR>");
                }
                rsTag.close();
            }
            out.println("</TABLE></div>");
        }
        
        //Close the connection
        statement.close();
        connection.close();
        statement = null;
        connection = null;
    } catch (SQLException msg) {
        out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
    } finally {
        if (statement != null) {
            try {
                statement.close();
            } catch (SQLException e) {}
            statement = null;
        }
        
        if (connection != null) {
            try {
                connection.close();
            } catch (SQLException e) {}
            connection = null;
        }
    }
    %>
    <br>
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
