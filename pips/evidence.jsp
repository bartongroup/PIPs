<%-- 
    Document   : evidence
    Created on : 26-Jun-2008, 09:16:09
    Author     : mmcdowall
    Description: Break down of evidence:
                    Correlation of gene expression
                    Orthologues
                    Co-occurrence of domains
                    Location with the cell
                    PTMS
                    Pfam
--%>

<%@ page contentType="text/html"%>
<%@ page pageEncoding ="UTF-8"%>
<%@ page language ="java" %>
<%@ page import ="java.sql.*" %>
<%@ page import="java.security.*" %>
<%@ page import ="java.text.*" %>
<%@ page import ="java.text.Collator.*" %>
<%@ page import = "java.util.*" %>
<%@ page import="java.io.*" %>

<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<jsp:include page="header.txt" />
        
        <div class="interactions">
<%
    try {
        Class.forName("com.mysql.jdbc.Driver");
    } catch(ClassNotFoundException msg) {
        out.println("Error loading driver: " + msg.getMessage());
    }
    
    out.println("<script type=\"text/javascript\" src=\"lib/wz_tooltip.js\"></script>");
    //out.println("<script type=\"text/javascript\" src=\"tip_balloon.js\"></script>");
    
    //Marks the connection to the server
    Connection connection = null;
    Statement statement = null;
    try {
        connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
        statement = connection.createStatement();
        
        String prot_ID = sanitize.cleanProtID(request.getParameter("Prot"));
        String modules = sanitize.cleanMod(request.getParameter("modules"));
        String usrLR = sanitize.cleanLR(request.getParameter("LR"));
        String Interactions = sanitize.cleanInteractions(request.getParameter("Interactions"));
        
        String p1_ID = sanitize.cleanProtID(request.getParameter("Prot1"));
        String p2_ID = sanitize.cleanProtID(request.getParameter("Prot2"));
        String p1_Name = "";
        String p2_Name = "";
        String p1_HPRD = "";
        String p2_HPRD = "";
        String geLR = "";
        String orthLR = "";
        String combLR = "";
        String transLR = "";
        String totalLR = "";
        int sigFig = 3;
        
        ResultSet rs = statement.executeQuery("select truncate(Expression_score,2), truncate(Ortho_score,2), truncate(Combined_score,2), truncate(Transitive_score,2), format(Total_score,0) from WWWInteractionPredictions where ((Protein1_ID=\"" + p1_ID + "\" and Protein2_ID=\"" + p2_ID + "\") or (Protein1_ID=\"" + p2_ID + "\" and Protein2_ID=\"" + p1_ID + "\"));");
        if (rs.next()) {
            String concatInt = "";
            String val = "";
            String line = rs.getString(1);
            for (int j=0; j<line.length(); j++) {
                if (line.charAt(j)!=',') {
                    concatInt = concatInt + line.charAt(j);
                }
            }
            double ln;
            double lr = Double.parseDouble(concatInt);
            if (lr!=1.0) {
                lr = lr/400;
                if (lr>=1000.0) {
                    ln = ((lr/10)%1)*10;
                    ln = lr - ln;
                } else if (lr>=100.0) {
                    ln = lr%1;
                    ln = lr - ln;
                } else {
                    ln = lr;
                }
                

                int sigCount = 0;
                boolean startSig = false;
                //val = concatInt;
                val = String.valueOf(ln);
                concatInt = "";
                if (ln>1000.0) {
                    concatInt = concatInt + val.charAt(0);
                    concatInt = concatInt + ".";
                    concatInt = concatInt + val.charAt(1);
                    concatInt = concatInt + val.charAt(2);
                    concatInt = concatInt + val.charAt(3);
                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                    double cV = Double.parseDouble(concatInt);
                    concatInt = fmtObj.format(cV);
                    concatInt = concatInt + "E";
                    Integer lI = new Integer(val.length()-3);
                    concatInt = concatInt + lI.toString();
                } else if (ln>1.0) {
                    //out.println(ln + "\t1");
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig) {
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV);
                            break;
                        } else {
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                } else if (ln==1.0) {
                    //out.println(ln + "\t2");
                    concatInt = "N/A";
                } else if (ln<1.0) {
                    //out.println(ln + "\t3");
                    int sigStart = 0;
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig+1) {
                            break;
                        } else {
                            if (!startSig) {
                                sigStart = concatInt.length();
                            }
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                    if (ln<0.01) {
                        if (!concatInt.contains("E")) {
                            String newVal = concatInt.substring(sigStart,concatInt.length());
                            concatInt = newVal.charAt(0) + "." + newVal.substring(1, newVal.length());
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV) + "E-" + (sigStart-1);
                        } else {
                            concatInt = val;
                        }
                    } else {
                        DecimalFormat fmtObj = new DecimalFormat("####0.000");
                        double cV = Double.parseDouble(concatInt);
                        concatInt = fmtObj.format(cV);
                    }
                } else {
                    if (val.length()-val.indexOf(".")>=5) {
                        //out.println(val.length()-val.indexOf("."));
                        concatInt = val.substring(0, val.indexOf(".")+5);
                    } else {
                        concatInt = val;
                    }
                }
            } else {
                concatInt = "N/A";
            }
            geLR = concatInt;
            concatInt = "";
            val = "";
            line = rs.getString(2);
            for (int j=0; j<line.length(); j++) {
                if (line.charAt(j)!=',') {
                    concatInt = concatInt + line.charAt(j);
                }
            }
            ln = Double.parseDouble(concatInt);
            lr = ln/400;
            if (lr>=1000.0) {
                ln = ((lr/10)%1)*10;
                ln = lr - ln;
            } else if (lr>=100.0) {
                ln = lr%1;
                ln = lr - ln;
            } else {
                ln = lr;
            }
            //val = concatInt;
            concatInt = "";
            int sigCount = 0;
            boolean startSig = false;
            val = String.valueOf(ln);
            
            if (ln>1000.0) {
                concatInt = concatInt + val.charAt(0);
                concatInt = concatInt + ".";
                concatInt = concatInt + val.charAt(1);
                concatInt = concatInt + val.charAt(2);
                concatInt = concatInt + val.charAt(3);
                DecimalFormat fmtObj = new DecimalFormat("####0.00");
                double cV = Double.parseDouble(concatInt);
                concatInt = fmtObj.format(cV);
                concatInt = concatInt + "E";
                Integer lI = new Integer(val.length()-3);
                concatInt = concatInt + lI.toString();
            } else if (ln>=1.0) {
                //out.println("1");
                for (int j=0; j<val.length(); j++) {
                    if (val.charAt(j)=='0' && j==0) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='0' && startSig==false) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='.') {
                        concatInt = concatInt + ".";
                    } else if (sigCount==sigFig) {
                        DecimalFormat fmtObj = new DecimalFormat("####0.00");
                        double cV = Double.parseDouble(concatInt);
                        concatInt = fmtObj.format(cV);
                        break;
                    } else {
                        startSig = true;
                        sigCount++;
                        concatInt = concatInt + val.charAt(j);
                    }
                }
            } else if (ln==0.025) {
                concatInt = "N/A";
            } else if (ln<1.0) {
                int sigStart = 0;
                for (int j=0; j<val.length(); j++) {
                    if (val.charAt(j)=='0' && j==0) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='0' && startSig==false) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='.') {
                        concatInt = concatInt + ".";
                    } else if (sigCount==sigFig+1) {
                        break;
                    } else {
                        if (!startSig) {
                            sigStart = concatInt.length();
                        }
                        startSig = true;
                        sigCount++;
                        concatInt = concatInt + val.charAt(j);
                    }
                }
                if (ln<0.01) {
                    if (!concatInt.contains("E")) {
                        String newVal = concatInt.substring(sigStart,concatInt.length());
                        concatInt = newVal.charAt(0) + "." + newVal.substring(1, newVal.length());
                        DecimalFormat fmtObj = new DecimalFormat("####0.00");
                        double cV = Double.parseDouble(concatInt);
                        concatInt = fmtObj.format(cV) + "E-" + (sigStart-1);
                    } else {
                         concatInt = val;
                    }
                } else {
                    DecimalFormat fmtObj = new DecimalFormat("####0.000");
                    double cV = Double.parseDouble(concatInt);
                    concatInt = fmtObj.format(cV);
                }
            } else {
                if (val.length()-val.indexOf(".")>=5) {
                    //out.println(val.length()-val.indexOf("."));
                    concatInt = val.substring(0, val.indexOf(".")+5);
                } else {
                    concatInt = val;
                }
            }
            orthLR = concatInt;
            concatInt = "";
            line = rs.getString(3);
            for (int j=0; j<line.length(); j++) {
                if (line.charAt(j)!=',') {
                    concatInt = concatInt + line.charAt(j);
                }
            }
            ln = Double.parseDouble(concatInt);
            if (ln!=1.0) {
                lr = ln/400;
                if (lr>=1000.0) {
                    ln = ((lr/10)%1)*10;
                    ln = lr - ln;
                } else if (lr>=100.0) {
                    ln = lr%1;
                    ln = lr - ln;
                } else {
                    ln = lr;
                }
                //val = concatInt;
                concatInt = "";
                sigCount = 0;
                startSig = false;
                val = String.valueOf(ln);
                if (ln>1000.0) {
                    concatInt = concatInt + val.charAt(0);
                    concatInt = concatInt + ".";
                    concatInt = concatInt + val.charAt(1);
                    concatInt = concatInt + val.charAt(2);
                    concatInt = concatInt + val.charAt(3);
                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                    double cV = Double.parseDouble(concatInt);
                    concatInt = fmtObj.format(cV);
                    concatInt = concatInt + "E";
                    Integer lI = new Integer(val.length()-3);
                    concatInt = concatInt + lI.toString();
                } else if (ln>=1.0) {
                    //out.println("1");
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig) {
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV);
                            break;
                        } else {
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                } else if (ln == 0.025) {
                   concatInt = "N/A";
                } else if (ln<1.0) {
                    int sigStart = 0;
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig+1) {
                            break;
                        } else {
                            if (!startSig) {
                                sigStart = concatInt.length();
                            }
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                    if (ln<0.01) {
                        if (!concatInt.contains("E")) {
                            String newVal = concatInt.substring(sigStart,concatInt.length());
                            concatInt = newVal.charAt(0) + "." + newVal.substring(1, newVal.length());
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV) + "E-" + (sigStart-1);
                        } else {
                            concatInt = val;
                        }
                    } else {
                        DecimalFormat fmtObj = new DecimalFormat("####0.000");
                        double cV = Double.parseDouble(concatInt);
                        concatInt = fmtObj.format(cV);
                    }
                } else {
                    if (val.length()-val.indexOf(".")>=5) {
                        //out.println(val.length()-val.indexOf("."));
                        concatInt = val.substring(0, val.indexOf(".")+5);
                    } else {
                        concatInt = val;
                    }
                }
            } else {
                concatInt = "N/A";
            }
            combLR = concatInt;
            concatInt = "";
            line = rs.getString(4);
            for (int j=0; j<line.length(); j++) {
                if (line.charAt(j)!=',') {
                    concatInt = concatInt + line.charAt(j);
                }
            }
            ln = Double.parseDouble(concatInt);
            if (ln!=1.0) {
                lr = ln/400;
                if (lr>=1000.0) {
                    ln = ((lr/10)%1)*10;
                    ln = lr - ln;
                } else if (lr>=100.0) {
                    ln = lr%1;
                    ln = lr - ln;
                } else {
                    ln = lr;
                }
                //val = concatInt;
                concatInt = "";
                sigCount = 0;
                startSig = false;
                val = String.valueOf(ln);
                if (ln>1000.0) {
                    concatInt = concatInt + val.charAt(0);
                    concatInt = concatInt + ".";
                    concatInt = concatInt + val.charAt(1);
                    concatInt = concatInt + val.charAt(2);
                    concatInt = concatInt + val.charAt(3);
                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                    double cV = Double.parseDouble(concatInt);
                    concatInt = fmtObj.format(cV);
                    concatInt = concatInt + "E";
                    Integer lI = new Integer(val.length()-3);
                    concatInt = concatInt + lI.toString();
                } else if (ln>=1.0) {
                    //out.println("1");
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig) {
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV);
                            break;
                        } else {
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                } else if (ln<1.0) {
                    int sigStart = 0;
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig+1) {
                            break;
                        } else {
                            if (!startSig) {
                                sigStart = concatInt.length();
                            }
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                    if (ln<0.01) {
                        if (!concatInt.contains("E")) {
                            String newVal = concatInt.substring(sigStart,concatInt.length());
                            concatInt = newVal.charAt(0) + "." + newVal.substring(1, newVal.length());
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV) + "E-" + (sigStart-1);
                        } else {
                            concatInt = val;
                        }
                    } else {
                        DecimalFormat fmtObj = new DecimalFormat("####0.000");
                        double cV = Double.parseDouble(concatInt);
                        concatInt = fmtObj.format(cV);
                    }
                } else {
                    if (val.length()-val.indexOf(".")>=5) {
                        //out.println(val.length()-val.indexOf("."));
                        concatInt = val.substring(0, val.indexOf(".")+5);
                    } else {
                        concatInt = val;
                    }
                }
            } else {
                concatInt = "N/A";
            }
            transLR = concatInt;
            concatInt = "";
            line = rs.getString(5);
            
            for (int j=0; j<line.length(); j++) {
                if (line.charAt(j)!=',') {
                    concatInt = concatInt + line.charAt(j);
                }
            }
            lr = Double.parseDouble(concatInt);
            lr = lr/400;
            val = Double.toString(lr);
            if (lr>=1000.0) {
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
            } else if (lr>=100.0) {
                ln = lr%1;
                ln = lr - ln;
            } else {
                ln = lr;
            }
            //Double.
            
            //out.println(line + "\t" + concatInt.length() + "\t" + concatInt + "\t" + lr + "\t" + val + "\t" + ln);
            concatInt = "";
            sigCount = 0;
            startSig = false;
            val = String.valueOf(ln);
            if (ln>1000.0) {
                concatInt = concatInt + val.charAt(0);
                concatInt = concatInt + ".";
                concatInt = concatInt + val.charAt(1);
                concatInt = concatInt + val.charAt(2);
                concatInt = concatInt + val.charAt(3);
                DecimalFormat fmtObj = new DecimalFormat("####0.00");
                double cV = Double.parseDouble(concatInt);
                concatInt = fmtObj.format(cV);
                concatInt = concatInt + "E";
                Integer lI = new Integer(val.length()-3);
                concatInt = concatInt + lI.toString();
            } else if (ln>1.0) {
                //out.println("1");
                for (int j=0; j<val.length(); j++) {
                    if (val.charAt(j)=='0' && j==0) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='0' && startSig==false) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='.') {
                        concatInt = concatInt + ".";
                    } else if (sigCount==sigFig) {
                        DecimalFormat fmtObj = new DecimalFormat("####0.00");
                        double cV = Double.parseDouble(concatInt);
                        concatInt = fmtObj.format(cV);
                        break;
                    } else {
                        startSig = true;
                        sigCount++;
                        concatInt = concatInt + val.charAt(j);
                    }
                }
            } else if (ln==1.0) {
                concatInt = "N/A";
            } else if (ln<1) {
                int sigStart = 0;
                for (int j=0; j<val.length(); j++) {
                    if (val.charAt(j)=='0' && j==0) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='0' && startSig==false) {
                        concatInt = concatInt + "0";
                    } else if (val.charAt(j)=='.') {
                        concatInt = concatInt + ".";
                    } else if (sigCount==sigFig+1) {
                        break;
                    } else {
                        if (!startSig) {
                            sigStart = concatInt.length();
                        }
                        startSig = true;
                        sigCount++;
                        concatInt = concatInt + val.charAt(j);
                    }
                }
                if (ln<0.01) {
                    if (!concatInt.contains("E")) {
                        String newVal = concatInt.substring(sigStart,concatInt.length());
                        concatInt = newVal.charAt(0) + "." + newVal.substring(1, newVal.length());
                        DecimalFormat fmtObj = new DecimalFormat("####0.00");
                        double cV = Double.parseDouble(concatInt);
                        concatInt = fmtObj.format(cV) + "E-" + (sigStart-1);
                    } else {
                        concatInt = val;
                    }
                } else {
                    DecimalFormat fmtObj = new DecimalFormat("####0.000");
                    double cV = Double.parseDouble(concatInt);
                    concatInt = fmtObj.format(cV);
                }
            } else {
                if (val.length()-val.indexOf(".")>=5) {
                    //out.println(val.length()-val.indexOf("."));
                    concatInt = val.substring(0, val.indexOf(".")+5);
                } else {
                    concatInt = val;
                }
            }
            totalLR = concatInt;
        }
        //rs.getStatement().close();
        
        rs = statement.executeQuery("select p.Name, o.Accession from Protein as p, Other_Accession as o where p.ID=\"" + p1_ID + "\" and o.Source=\"HPRD\" and o.Protein_ID=p.ID;");
        if (rs.next()) {
        	p1_Name = rs.getString(1);
                String HPRD_accn = rs.getString(2);
                String[] HPRD_id = HPRD_accn.split("_");
                p1_HPRD = HPRD_id[1];
        }
        //rs.getStatement().close();
        rs = statement.executeQuery("select Name, Accession from Protein where ID=\"" + p1_ID + "\";");
        if (rs.next()) {
            if (rs.getString(1)!=null) {
                p1_Name = rs.getString(1);
            } else {
                p1_Name = rs.getString(2);
            }
        }
        //rs.getStatement().close();
        
        rs = statement.executeQuery("select p.Name, o.Accession from Protein as p, Other_Accession as o where p.ID=\"" + p2_ID + "\" and o.Source=\"HPRD\" and o.Protein_ID=p.ID;");
        if (rs.next()) {
        	p2_Name = rs.getString(1);
                String HPRD_accn = rs.getString(2);
                String[] HPRD_id = HPRD_accn.split("_");
                p2_HPRD = HPRD_id[1];
        } 
        //rs.getStatement().close();
        rs = statement.executeQuery("select Name, Accession from Protein where ID=\"" + p2_ID + "\";");
        if (rs.next()) {
            if (rs.getString(1)!=null) {
                p2_Name = rs.getString(1);
            } else {
                p2_Name = rs.getString(2);
            }
        }
        //rs.getStatement().close();
        
        
        /*
         *  Gene Expression
         *  Get the correlation score between the two proteins
         */
        String geCorrel = "0";
        rs = statement.executeQuery("select * from ArrayCorrelation2 where ((Protein1_ID=\"" + p1_ID + "\" and Protein2_ID=\"" + p2_ID + "\") or (Protein1_ID=\"" + p2_ID + "\" and Protein2_ID=\"" + p1_ID + "\")) and CorrelationDescription_ID = 1;");
        if (rs.next()) {
            DecimalFormat fmtObj = new DecimalFormat("####0.00");
            geCorrel = rs.getString(4);
            double v = Double.parseDouble(geCorrel);
            geCorrel = fmtObj.format(v);
        }
        //rs.getStatement().close();
        
        
        /*
         * Orthology
         * If the protein has orthologues, from what spp are they and what
         * what are theInParanoid scores?
         */
        ArrayList orthProt = new ArrayList();     //Arraylist of ["p1ID","p1Name","p2Accession","prot1score",
                                                  //              "p2ID","p2Name","p2Accession","prot2score",
                                                  //              "spp"]

        ArrayList orthEvidence = new ArrayList(); //ArrayList of ["Y2H","Immunoprecipitation", ...]
        ArrayList orthReference = new ArrayList(); // ArrayList of ["198123131", ...]
        boolean yeast = false;
        boolean fly = false;
        boolean worm = false;
        boolean thresholdBest = false;
        float score1 = 0;
        float score2 = 0;
        int orthprotID1 = 0;
        int orthprotID2 = 0;
        
        rs = statement.executeQuery("select o1.Score_value, o2.Score_value, o1.Protein2_ID, o2.Protein2_ID, " +
                        "p3.Name, p3.Accession, p3.Taxon_ID, p4.Name, p4.Accession, t.Common_name " +
                        "from Orthologues as o1, Orthologues as o2, Protein as p1, Protein as p2, Protein as p3, Protein as p4, Taxon as t where " +
                        "o1.Protein1_ID = " + p1_ID + " and o2.Protein1_ID = " + p2_ID + 
                        " and p1.ID = o1.Protein2_ID and p2.ID = o2.Protein2_ID and p3.ID = o1.Protein2_ID and p4.ID = o2.Protein2_ID and " + 
                        "p1.Taxon_ID = p2.Taxon_ID and t.ID=p4.Taxon_ID;");
        
        while (rs.next() && !(thresholdBest && ((yeast && fly) || (yeast && worm) || (fly && worm)))){
            score1 = rs.getFloat(1);
            score2 = rs.getFloat(2);
            
            String[] orthProtPair = new String[9];
            orthProtPair[0] = rs.getString(3);
            orthProtPair[1] = rs.getString(5);
            orthProtPair[2] = rs.getString(6);
            orthProtPair[3] = rs.getString(1);
            orthProtPair[4] = rs.getString(4);
            orthProtPair[5] = rs.getString(8);
            orthProtPair[6] = rs.getString(9);
            orthProtPair[7] = rs.getString(2);
            orthProtPair[8] = rs.getString(10);
            orthProt.add(orthProtPair);
        }
        //rs.getStatement().close();
        
        for (int i=0; i<orthProt.size(); i++) {
            ArrayList expType = new ArrayList();
            ArrayList refList = new ArrayList();
            String[] orthProtPair = (String[])orthProt.get(i);
            /*out.println("<p>" + "select Experiment_type, PUBMEDreferences from Interaction where (Protein1_ID = \"" +
                orthProtPair[0] + "\" and Protein2_ID = \"" + orthProtPair[4] + "\") or (Protein2_ID = \"" +
                orthProtPair[0] + "\" and Protein1_ID = \"" + orthProtPair[4] + "\");" + "</p>");*/
            rs = statement.executeQuery("select Experiment_type, PUBMEDreferences from Interaction where (Protein1_ID = \"" +
                orthProtPair[0] + "\" and Protein2_ID = \"" + orthProtPair[4] + "\") or (Protein2_ID = \"" +
                orthProtPair[0] + "\" and Protein1_ID = \"" + orthProtPair[4] + "\");");
                
            while (rs.next() && !(thresholdBest && ((yeast && fly) || (yeast && worm) || (fly && worm)))){
                String experiment_type = rs.getString(1);
                String reference_type = rs.getString(2);
                //System.out.println("interaction: " + experiment_type);
                if (experiment_type.matches(".*Y2H.*") || experiment_type.matches(".*MS.*") || experiment_type.matches(".*Immunoprecipitation.*")
                    || experiment_type.matches(".*SurfacePlasmonResonance.*") || experiment_type.matches(".*XrayDiffraction.*")
                    || experiment_type.matches(".*Xlinking.*") || experiment_type.matches(".*CompetitionBinding.*")
                    || experiment_type.matches(".*Immunofluorescence.*") || experiment_type.matches(".*GelRetardationAssay.*")
                    || experiment_type.matches(".*AffinityChromatography.*") || experiment_type.matches(".*InVitroBinding.*")
                    || experiment_type.matches(".*InVitro.*") || experiment_type.matches(".*InVivo.*") || experiment_type.matches(".*FarWestern.*")
                    || experiment_type.matches(".*pullDown.*") || experiment_type.matches(".*AffinityCaptureMS.*")
                    || experiment_type.matches(".*EpistaticMiniArrayProfile.*") || experiment_type.matches(".*AffinityCaptureWestern.*")
                    || experiment_type.matches(".*BiochemicalActivity.*") || experiment_type.matches(".*CoCrystalStructure.*")
                    || experiment_type.matches(".*FRET.*") || experiment_type.matches(".*ReconstitutedComplex.*")
                    || experiment_type.matches(".*CoLocalization.*") || experiment_type.matches(".*CoPurification.*")
                    || experiment_type.matches(".*CoFractionation.*") || experiment_type.matches(".*Other.*")){
                    //System.out.println("acceptable interaction");
                    
                    String[] expList = experiment_type.split(",");
                    for (int j=0; j<expList.length; j++) {
                        //out.println(expList[j] + ",");
                        if (expType.indexOf(expList[j])<0) {
                            expType.add(expList[j]);
                        }
                    }
                    
                    String[] ref = reference_type.split(",");
                    for (int j=0; j<ref.length; j++) {
                        //out.println(expList[j] + ",");
                        if (refList.indexOf(ref[j])<0) {
                            refList.add(ref[j]);
                        }
                    }
                }
            }
            //rs.getStatement().close();
            orthEvidence.add(expType);
            orthReference.add(refList);
        }
        
        
        /*
         * Co-occurrence of Domains
         * If the protein has domain co-occurrence
         */
        ArrayList p1Motifs = new ArrayList();
        ArrayList p2Motifs = new ArrayList();
        ArrayList motifScores = new ArrayList();
        
        rs = statement.executeQuery("select m.Name, m.Identifier, m.Type, m.ID from Has_motif as h, Motif as m where h.Motif_ID=m.ID and Protein_ID=\"" + p1_ID + "\" and h.Source not like \"Prosite\";");
        while (rs.next()) {
            String[] m = new String[4];
            m[0] = rs.getString(1);
            m[1] = rs.getString(2);
            m[2] = rs.getString(3);
            m[3] = rs.getString(4);
            p1Motifs.add(m);
        }
        //rs.getStatement().close();
        rs = statement.executeQuery("select m.Name, m.Identifier, m.Type, m.ID from Has_motif as h, Motif as m where h.Motif_ID=m.ID and Protein_ID=\"" + p2_ID + "\" and h.Source not like \"Prosite\";");
        while (rs.next()) {
            String[] m = new String[4];
            m[0] = rs.getString(1);
            m[1] = rs.getString(2);
            m[2] = rs.getString(3);
            m[3] = rs.getString(4);
            p2Motifs.add(m);
        }
        //rs.getStatement().close();
        
        if (p1Motifs.size()>0 && p2Motifs.size()>0) {
            String[] m = (String[])p1Motifs.get(0);
            //out.println(p1Motifs.size() + "\t" + p2Motifs.size());
            String p1Chi1 = "s.Motif1_ID = \"" + m[3] + "\"";
            String p1Chi2 = "s.Motif2_ID = \"" + m[3] + "\"";
            
            m = (String[])p2Motifs.get(0);
            String p2Chi1 = "s.Motif1_ID = \"" + m[3] + "\"";
            String p2Chi2 = "s.Motif2_ID = \"" + m[3] + "\"";
            
            for (int i=1; i<p1Motifs.size(); i++) {
                m = (String[])p1Motifs.get(i);
                p1Chi1 = p1Chi1 + " or s.Motif1_ID = \"" + m[3] + "\"";
                p1Chi2 = p1Chi2 + " or s.Motif2_ID = \"" + m[3] + "\"";
            }
            
            for (int i=1; i<p2Motifs.size(); i++) {
                m = (String[])p2Motifs.get(i);
                p2Chi1 = p2Chi1 + " or s.Motif1_ID = \"" + m[3] + "\"";
                p2Chi2 = p2Chi2 + " or s.Motif2_ID = \"" + m[3] + "\"";
            }
            
            //p1Chi1 = p1Chi1 + ")";
            //p1Chi2 = p1Chi2 + ")";
            //p2Chi1 = p1Chi1 + ")";
            //p2Chi2 = p1Chi2 + ")";
            
            //out.println("select m1.Identifier, m2.Identifier, ChiSquareYates " +
            //        "from MotifPairScore as s, Motif as m1, Motif as m2 " +
            //        "where (((" + p1Chi1 + ") and (" + p2Chi2 + ")) or ((" + p1Chi2 + ") and (" + p2Chi1 + "))) " +
            //        "and s.Motif1_ID=m1.ID and s.Motif2_ID=m2.ID order by ChiSquareYates desc;");
            
            rs = statement.executeQuery("select m1.Identifier, m1.Name, m1.ID, m2.Identifier, m2.Name, m2.ID, ChiSquareYates " +
                    "from MotifPairScore as s, Motif as m1, Motif as m2 " +
                    "where (((" + p1Chi1 + ") and (" + p2Chi2 + ")) or ((" + p1Chi2 + ") and (" + p2Chi1 + "))) " +
                    "and s.Motif1_ID=m1.ID and s.Motif2_ID=m2.ID order by ChiSquareYates desc;");
            //int count = 0;
            while (rs.next()) {
                String[] s = new String[7];
                s[0] = rs.getString(1);
                s[1] = rs.getString(2);
                s[2] = rs.getString(4);
                s[3] = rs.getString(5);
                s[4] = rs.getString(7);
                s[5] = rs.getString(3);
                s[6] = rs.getString(6);
                motifScores.add(s);
                //count += 1;
            }
            //out.println(count);
            //rs.getStatement().close();
        }
        
        
        /*
         * Co-localisation
         * Where in the cell are the proteins located?
         */
        ArrayList p1_Local = new ArrayList();
        ArrayList p2_Local = new ArrayList();
        
        rs = statement.executeQuery("select L.Name, l.PUBMEDreferences from Localization as L, Protein as p, Is_located_in as l where p.ID=l.Protein_ID and l.Localization_ID=L.ID and p.ID=\"" + p1_ID + "\";");
        while (rs.next()) {
            String[] l = new String[2];
            l[0] = rs.getString(1);
            l[1] = rs.getString(2);
            p1_Local.add(l);
        }
        //rs.getStatement().close();
        rs = statement.executeQuery("select L.Name, l.PUBMEDreferences from Localization as L, Protein as p, Is_located_in as l where p.ID=l.Protein_ID and l.Localization_ID=L.ID and p.ID=\"" + p2_ID + "\";");
        while (rs.next()) {
            String[] l = new String[2];
            l[0] = rs.getString(1);
            l[1] = rs.getString(2);
            p2_Local.add(l);
        }
        //rs.getStatement().close();
        
        
        /*
         * Co-occurrence of Post-translational Modifications
         * What PTMs occur to each protein?
         */
        ArrayList p1_PTM = new ArrayList();
        ArrayList p2_PTM = new ArrayList();
        
        rs = statement.executeQuery("select PTM, Position, Comment from PTMs where Protein_ID=\"" + p1_ID + "\"");
        while (rs.next()) {
            String[] ptm = new String[3];
            ptm[0] = rs.getString(1);
            ptm[1] = rs.getString(2);
            ptm[2] = rs.getString(3);
            p1_PTM.add(ptm);
        }
        //rs.getStatement().close();
        
        rs = statement.executeQuery("select PTM, Position, Comment from PTMs where Protein_ID=\"" + p2_ID + "\"");
        while (rs.next()) {
            String[] ptm = new String[3];
            ptm[0] = rs.getString(1);
            ptm[1] = rs.getString(2);
            ptm[2] = rs.getString(3);
            p2_PTM.add(ptm);
        }
        //rs.getStatement().close();
        
        
        
        /*
         * Transitive Module
         * What common interactions occur between the two proteins;
         */
        //ArrayList p1_Int = new ArrayList();
        ArrayList p1_Bridge = new ArrayList();
        //ArrayList p2_Int = new ArrayList();
        ArrayList p2_Bridge = new ArrayList();
        ArrayList common_Int = new ArrayList();
        Hashtable p1Hash = new Hashtable(1,1);
        Hashtable p2Hash = new Hashtable(1,1);
        Hashtable commonHash = new Hashtable(1,1);
        
        //rs = statement.executeQuery("select distinct if(p1.ID=\"" + p1_ID + "\", p2.Name, p1.Name), if(p1.ID=\"" + p1_ID + "\", p2.ID, p1.ID), truncate(EOC_score,2), truncate(Total_score,2) from WWWInteractionPredictions, Protein as p1, Protein as p2 where ((p1.ID<\"" + p1_ID + "\" and p2.ID=\"" + p1_ID + "\") or (p1.ID = \"" + p1_ID + "\")) and Protein1_ID = p1.ID and Protein2_ID = p2.ID and EOC_score > 10 order by EOC_score desc;");
        rs = statement.executeQuery("select distinct if(p1.ID=\"" + p1_ID + "\", p2.Name, p1.Name), if(p1.ID=\"" + p1_ID + "\", p2.ID, p1.ID), truncate(w.EOC_score,2), truncate(w.Total_score,2) from Protein as p1, Protein as p2, (select Protein1_ID, Protein2_ID, EOC_score, Total_score from WWWInteractionPredictions where Protein1_ID=\"" + p1_ID + "\" and EOC_score > 10 UNION ALL select Protein1_ID, Protein2_ID, EOC_score, Total_score from WWWInteractionPredictions where Protein2_ID=\"" + p1_ID + "\" and EOC_score > 10) as w where p1.ID = w.Protein1_ID and p2.ID = w.Protein2_ID order by w.EOC_score desc;");
        //out.println("select distinct if(p1.ID=\"" + p1_ID + "\", p2.Name, p1.Name), if(p1.ID=\"" + p1_ID + "\", p2.ID, p1.ID), truncate((Expression_score*Ortho_score*Combined_score),2), truncate(Total_score,2) from WWWInteractionPredictions, Protein as p1, Protein as p2 where ((p1.ID<\"" + p1_ID + "\" and p2.ID=\"" + p1_ID + "\") or (p1.ID = \"" + p1_ID + "\")) and Protein1_ID = p1.ID and Protein2_ID = p2.ID and (Expression_score*Ortho_score*Combined_score) > 10 order by (Expression_score*Ortho_score*Combined_score) desc;");
        while (rs.next()) {
            String[] p = new String[4];
            p[0] = rs.getString(1); // Name
            p[1] = rs.getString(3); // EOC
            p[2] = rs.getString(4); // Total
            p[3] = "N/A";
            p1Hash.put(rs.getString(2), p); // ID & p
            if (p1_Bridge.contains(rs.getString(2))==false) {
                p1_Bridge.add(rs.getString(2)); //Add ID to ArrayList
            }
        }
        //rs.getStatement().close();
        //rs = statement.executeQuery("select distinct if(p1.ID=\"" + p2_ID + "\", p2.Name, p1.Name), if(p1.ID=\"" + p2_ID + "\", p2.ID, p1.ID), truncate(EOC_score,2), truncate(Total_score,2) from WWWInteractionPredictions, Protein as p1, Protein as p2 where ((p1.ID<\"" + p2_ID + "\" and p2.ID=\"" + p2_ID + "\") or (p1.ID = \"" + p2_ID + "\")) and Protein1_ID = p1.ID and Protein2_ID = p2.ID and EOC_score > 10 order by EOC_score desc;");
        rs = statement.executeQuery("select distinct if(p1.ID=\"" + p2_ID + "\", p2.Name, p1.Name), if(p1.ID=\"" + p2_ID + "\", p2.ID, p1.ID), truncate(w.EOC_score,2), truncate(w.Total_score,2) from Protein as p1, Protein as p2, (select Protein1_ID, Protein2_ID, EOC_score, Total_score from WWWInteractionPredictions where Protein1_ID=\"" + p2_ID + "\" and EOC_score > 10 UNION ALL select Protein1_ID, Protein2_ID, EOC_score, Total_score from WWWInteractionPredictions where Protein2_ID=\"" + p2_ID + "\" and EOC_score > 10) as w where p1.ID = w.Protein1_ID and p2.ID = w.Protein2_ID order by w.EOC_score desc;");
        //out.println("select distinct if(p1.ID=\"" + p2_ID + "\", p2.Name, p1.Name), if(p1.ID=\"" + p2_ID + "\", p2.ID, p1.ID), truncate((Expression_score*Ortho_score*Combined_score),2), truncate(Total_score,2) from WWWInteractionPredictions, Protein as p1, Protein as p2 where ((p1.ID<\"" + p2_ID + "\" and p2.ID=\"" + p2_ID + "\") or (p1.ID = \"" + p2_ID + "\")) and Protein1_ID = p1.ID and Protein2_ID = p2.ID and (Expression_score*Ortho_score*Combined_score) > 10 order by (Expression_score*Ortho_score*Combined_score) desc;");
        while (rs.next()) {
            String[] p = new String[4];
            p[0] = rs.getString(1); // Name
            p[1] = rs.getString(3); // EOC
            p[2] = rs.getString(4); // Total
            p[3] = "N/A";
            p2Hash.put(rs.getString(2), p); // ID & p
            if (p2_Bridge.contains(rs.getString(2))==false) {
                p2_Bridge.add(rs.getString(2)); //Add ID to ArrayList
            }
        }
        //rs.getStatement().close();
        for (int i=0; i<p1_Bridge.size(); i++) {
            if (p2_Bridge.contains((String)p1_Bridge.get(i)) == true) {
                //out.println((String)p1_Bridge.get(i) + "\t" + (String)p2_Bridge.get(p2_Bridge.indexOf((String)p1_Bridge.get(i))));
                String[] p1Bridge = (String[])p1Hash.get((String)p1_Bridge.get(i));
                String[] p2Bridge = (String[])p2Hash.get((String)p2_Bridge.get(p2_Bridge.indexOf((String)p1_Bridge.get(i))));
                String[] pBridge = new String[5];
                pBridge[0] = p1Bridge[0];
                //p1Bridge[1];
                
                //out.println(p1Bridge[0] + "\t" + p1Bridge[1] + "\t" + p1Bridge[2] + "\t" + p2Bridge[0] + "\t" + p2Bridge[1] + "\t" + p2Bridge[2]);
                
                String concatInt = "";
                String val = p1Bridge[1];
                double lr, ln;
                int sigCount = 0;
                boolean startSig = false;
                for (int j=0; j<val.length(); j++) {
                    if (val.charAt(j)!=',') {
                        concatInt = concatInt + val.charAt(j);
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
                val = String.valueOf(ln);
                sigCount = 0;
                startSig = false;
                concatInt = "";
                if (ln>=1000) {
                    //out.println(">1000");
                    concatInt = concatInt + val.charAt(0);
                    concatInt = concatInt + ".";
                    concatInt = concatInt + val.charAt(1);
                    concatInt = concatInt + val.charAt(2);
                    concatInt = concatInt + val.charAt(3);
                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                    double cV = Double.parseDouble(concatInt);
                    concatInt = fmtObj.format(cV);
                    concatInt = concatInt + "E";
                    int lI = val.indexOf(".");
                    concatInt = concatInt + (lI-1);
                    //System.out.println(concatInt);
                } else if (ln>1000) {
                    //out.println("First Escape");
                    concatInt = val;
                } else if (ln>=1) {
                    //out.println("1");
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig) {
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV);
                            break;
                        } else {
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                } else if (ln<1) {
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig) {
                            if (concatInt.length()>7) {
                                String newVal = concatInt.substring(concatInt.length()-3,concatInt.length());
                                concatInt = newVal.charAt(0) + "." + newVal.substring(1, newVal.length()) + val.charAt(j);
                                DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                double cV = Double.parseDouble(concatInt);
                                concatInt = fmtObj.format(cV) + "E-" + (concatInt.length()-4);
                            } else {
                                concatInt = concatInt + val.charAt(j);
                                DecimalFormat fmtObj = new DecimalFormat("####0.000");
                                double cV = Double.parseDouble(concatInt);
                                concatInt = fmtObj.format(cV);
                            }
                            break;
                        } else {
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                } else {
                    //out.println("Second Escape");
                    concatInt = val;
                }
                
                pBridge[1] = concatInt;
                
                val = p2Bridge[1];
                sigCount = 0;
                startSig = false;
                concatInt = "";
                for (int j=0; j<val.length(); j++) {
                    if (val.charAt(j)!=',') {
                        concatInt = concatInt + val.charAt(j);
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
                val = String.valueOf(ln);
                sigCount = 0;
                startSig = false;
                concatInt = "";
                if (ln>=1000) {
                    //out.println(">1000");
                    concatInt = concatInt + val.charAt(0);
                    concatInt = concatInt + ".";
                    concatInt = concatInt + val.charAt(1);
                    concatInt = concatInt + val.charAt(2);
                    concatInt = concatInt + val.charAt(3);
                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                    double cV = Double.parseDouble(concatInt);
                    concatInt = fmtObj.format(cV);
                    concatInt = concatInt + "E";
                    int lI = val.indexOf(".");
                    concatInt = concatInt + (lI-1);
                    //System.out.println(concatInt);
                } else if (ln>1000) {
                    //out.println("First Escape");
                    concatInt = val;
                } else if (ln>=1) {
                    //out.println("1");
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig) {
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatInt);
                            concatInt = fmtObj.format(cV);
                            break;
                        } else {
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                } else if (ln<1) {
                    for (int j=0; j<val.length(); j++) {
                        if (val.charAt(j)=='0' && j==0) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='0' && startSig==false) {
                            concatInt = concatInt + "0";
                        } else if (val.charAt(j)=='.') {
                            concatInt = concatInt + ".";
                        } else if (sigCount==sigFig) {
                            if (concatInt.length()>7) {
                                String newVal = concatInt.substring(concatInt.length()-3,concatInt.length());
                                concatInt = newVal.charAt(0) + "." + newVal.substring(1, newVal.length()) + val.charAt(j);
                                DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                double cV = Double.parseDouble(concatInt);
                                concatInt = fmtObj.format(cV) + "E-" + (concatInt.length()-4);
                            } else {
                                concatInt = concatInt + val.charAt(j);
                                DecimalFormat fmtObj = new DecimalFormat("####0.000");
                                double cV = Double.parseDouble(concatInt);
                                concatInt = fmtObj.format(cV);
                            }
                            break;
                        } else {
                            startSig = true;
                            sigCount++;
                            concatInt = concatInt + val.charAt(j);
                        }
                    }
                } else {
                    //out.println("Second Escape");
                    concatInt = val;
                }
                
                pBridge[2] = concatInt;
                pBridge[3] = p1Bridge[2];
                rs = statement.executeQuery("select distinct left(d.Name, 80) from DB_Object_Name as d, GOgene_association as g where g.Protein_id=\"" + (String)p1_Bridge.get(i) + "\" and d.id=g.DB_Object_Name_id;");
                if (rs.next()) {
                    pBridge[4] = rs.getString(1);
                } else {
                    pBridge[4] = p1Bridge[3];
                }
                commonHash.put((String)p1_Bridge.get(i), pBridge);
                if (common_Int.contains((String)p1_Bridge.get(i)) == false) {
                    common_Int.add((String)p1_Bridge.get(i));
                }
                //rs.getStatement().close();
            }
        }
        
        
        /*
         * 
         * 
         */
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
        log.println(date + "\t" + ipAddressString + "\tevidence.jsp\t" + p1_ID + "\t" + p2_ID);
        log.close();
        
        
        //PrintWriter out1 = new PrintWriter(new BufferedWriter(new FileWriter("/homes/www-pip/logs/evidence2.log", true)));
        //out1.println("Logging Check");
        //out1.close();
        /*  Results
         *  Display all the evidence along with the calculated LR values
         *  
         */
        out.println("<A href=html_form_action.jsp?&Interactions=Prot&Prot="+prot_ID+"&LR=" + Double.parseDouble(usrLR)/400 + "&Modules_check="+modules+" title=\"Back to Protein Details\"><<< Back to "+p1_Name+"</A><br>");
        
        out.println("<H2>Evidence of Interaction Between " + p1_Name + " and " + p2_Name + "</H2>");
        out.println("<P>The interaction score between " + p1_Name + " and " + p2_Name + " is " + totalLR + ".</P>");
        out.println("<P>This page provides the details about the evidence that was used to calculate the " +
                "interaction Score between the two proteins</P>");
        out.println("<P>The Scores that are listed with each module are based on the interaction score " +
                "where that module provides the only source of evidence.   The final Score is the integration of all " +
                "the sources of evidence.</P>");
        out.println("<TABLE border=1 class=\"table table-sm table-bordered pips-data-table\">");
        out.println("<TR>" +
                        "<TH>Feature</TH>" + 
                        "<TH>Evidence</TH>" + 
                        "<TH>Score (<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">?</A>)</TH>" +
                    "</TR>");
		
        out.println("<TR>");
        out.println("<TD BGCOLOR=#EEEEFF><A href=HelpDoc.jsp#e>Gene Expression</A></TD>");
        if (!geLR.equals("N/A")) {
            out.println("<TD BGCOLOR=#EEEEFF><p>Pearson's Correlation between " + p1_Name + " and " + p2_Name + " = " + geCorrel + "</p>");
            out.println("<p><font size=\"2\">The original expression data was collated from the NCBI GEO database. For further information about this dataset please refer to the <A href=http://www.ncbi.nlm.nih.gov/sites/entrez?db=gds&cmd=search&term=GDS596 title=\"Link to NCBI GEO website\">NCBI GEO dataset GDS596</A>.</font></p></TD>");
            out.println("<TD BGCOLOR=#EEEEFF>" + geLR + "</TD>");
            out.println("</TR>");
        } else {
            out.println("<TD BGCOLOR=#EEEEFF><p>N/A</p>");
            out.println("</TD>");
            out.println("<TD BGCOLOR=#EEEEFF>N/A</TD>");
            out.println("</TR>");
        }
        
        //Arraylist of ["p1ID","p1Name","p2Accession","prot1score",
        //              "p2ID","p2Name","p2Accession","prot2score",
        //              "spp"]
        out.println("<TR>");
        out.println("<TD><A href=HelpDoc.jsp#e>Orthology</A></TD>");
        out.println("<TD>");
        if (orthProt.size()>0) {
            out.println("<TABLE border=1 class=\"table table-sm table-bordered table-striped pips-data-table\">");
            out.println("<TR>" +
                    "<TH rowspan=\"2\">Organism</TH>" + 
                    "<TH colspan=\"2\">" + p1_Name + " Orthologue</TH>" + 
                    "<TH colspan=\"2\">" + p2_Name + " Orthologue</TH>" +
                    "<TH rowspan=\"2\">Experiment</TH>" +
                    "</TR>");
            out.println("<TR>" +
                    "<TH>Accession</TH>" + 
                    "<TH><A href=http://inparanoid.sbc.su.se/cgi-bin/index.cgi title=\"Link to InParanoid\">Inparalog Score</A></TH>" + 
                    "<TH>Accession</TH>" +
                    "<TH><A href=http://inparanoid.sbc.su.se/cgi-bin/index.cgi title=\"Link to InParanoid\">Inparalog Score</A></TH>" +
                    "</TR>");
            for (int i=0; i<orthProt.size(); i++) {
                String[] orthProtPair = (String[])orthProt.get(i);
                out.println("<TR>");
                out.println("<TD>" + orthProtPair[8] + "</TD>");
                if (orthProtPair[8].compareTo("bakers yeast") == 0) {
                    out.println("<TD><A href=http://db.yeastgenome.org/cgi-bin/locus.pl?locus=" + orthProtPair[2] + " title=\"Link to SGD\">" + orthProtPair[2] + "</A></TD>");
                    out.println("<TD>" + orthProtPair[3] + "</TD>");
                    out.println("<TD><A href=http://db.yeastgenome.org/cgi-bin/locus.pl?locus=" + orthProtPair[6] + " title=\"Link to SGD\">" + orthProtPair[6] + "</A></TD>");
                    out.println("<TD>" + orthProtPair[7] + "</TD>");
                } else if (orthProtPair[8].compareTo("worm") == 0) {
                    out.println("<TD><A href=http://www.uniprot.org/uniprot/" + orthProtPair[2] + " title=\"Link to UniProt\">" + orthProtPair[2] + "</A></TD>");
                    out.println("<TD>" + orthProtPair[3] + "</TD>");
                    out.println("<TD><A href=http://www.uniprot.org/uniprot/" + orthProtPair[6] + " title=\"Link to UniProt\">" + orthProtPair[6] + "</A></TD>");
                    out.println("<TD>" + orthProtPair[7] + "</TD>");
                } else if (orthProtPair[8].compareTo("fly") == 0) {
                    out.println("<TD><A href=http://www.uniprot.org/uniprot/" + orthProtPair[2] + " title=\"Link to UniProt\">" + orthProtPair[2] + "</A></TD>");
                    out.println("<TD>" + orthProtPair[3] + "</TD>");
                    out.println("<TD><A href=http://www.uniprot.org/uniprot/" + orthProtPair[6] + " title=\"Link to UniProt\">" + orthProtPair[6] + "</A></TD>");
                    out.println("<TD>" + orthProtPair[7] + "</TD>");
                } else {
                    out.println("<TD>" + orthProtPair[2] + "</TD>");
                    out.println("<TD>" + orthProtPair[3] + "</TD>");
                    out.println("<TD>" + orthProtPair[6] + "</TD>");
                    out.println("<TD>" + orthProtPair[7] + "</TD>");
                }
                
                ArrayList expType = (ArrayList)orthEvidence.get(i);
                out.println("<TD><UL>");
                for (int j=0; j<expType.size(); j++) {
                    out.println("<LI>" + (String)expType.get(j));
                }
                
                ArrayList refList = (ArrayList)orthReference.get(i);
                if (refList.size()>0) {
                    String rL = (String)refList.get(0);
                    for (int j=1; j<refList.size(); j++) {
                        rL = rL + "," + (String)refList.get(j);
                    }
                    out.println("</UL><P><A HREF=\"http://www.ncbi.nlm.nih.gov/pubmed/" + rL + "\"  title=\"Link to PubMed\">Get References From PubMed</A></P></TD>");
                } else {
                    out.println("</UL></TD>");
                }
                out.println("</TR>");
            }
            out.println("</TABLE>");
            out.println("<P>The Inparalog Score is calculated by InParanoid</P>");
            out.println("<P>The experiment type Other refers to techniques other " +
                    "than Y2H, MS, Immunoprecipitation, SurfacePlasmonResonance, " +
                    "XrayDiffraction, Xlinking, CompetitionBinding, Immunofluorescence, " +
                    "GelRetardationAssay, AffinityChromatography, InVitroBinding, " +
                    "InVitro, InVivo, FarWestern, pullDown, AffinityCaptureMS, " +
                    "EpistaticMiniArrayProfile, AffinityCaptureWestern, " +
                    "BiochemicalActivity, CoCrystalStructure, FRET, ReconstitutedComplex, " +
                    "CoLocalization, CoPurification or CoFractionation.</P>");
            out.println("</TD>");
            out.println("<TD>" + orthLR + "</TD>");
        } else {
        	out.println("N/A");
                out.println("</TD>");
                out.println("<TD>N/A</TD>");
        }
        out.println("</TR>");
        
        
        //p1Motifs
        //p2Motifs
	//motifScores
        out.println("<TR>");
        if (!combLR.equals("N/A")) {
            out.println("<TD BGCOLOR=#EEEEFF><A href=HelpDoc.jsp#e>Domains</A></TD>");
            out.println("<TD BGCOLOR=#EEEEFF>");

            if (motifScores.size()>0) {
                out.println("Domains present in " + p1_Name + " and " + p2_Name + ":");
                out.println("<center><TABLE border=1 class=\"table table-sm table-bordered pips-data-table\">");
                out.println("<TR>" +
                            "<TH>Domains in " + p1_Name + "</TH>" + 
                            "<TH width=20px></TH>" +
                            "<TH>Domains in " + p2_Name + "</TH>" +
                            "</TR><TR>");
                out.println("<TD>" +
                        "<TABLE class=\"table table-sm table-bordered pips-data-table\">");
                ArrayList p1M = new ArrayList();
                ArrayList p2M = new ArrayList();
                for (int i=0; i<p1Motifs.size(); i++) {
                    String[] m = (String[])p1Motifs.get(i);
                    p1M.add(m[1]);
                    out.println("<TR><TD><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + m[1] + "\" title=\"Link to InterPro\">" + m[1] + "</a></TD>");
                    out.println("<TD>" + m[0] + "</TD></TR>");
                }
                out.println("</TABLE></TD>");

                out.println("<TD></TD>");

                out.println("<TD>" +
                        "<TABLE class=\"table table-sm table-bordered pips-data-table\">");	
                for (int i=0; i<p2Motifs.size(); i++) {
                    String[] m = (String[])p2Motifs.get(i);
                    p2M.add(m[1]);
                    out.println("<TR><TD><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + m[1] + "\" title=\"Link to InterPro\">" + m[1] + "</a></TD>");
                    out.println("<TD>" + m[0] + "</TD></TR>");
                }
                out.println("</TABLE></TD>");
                out.println("</TR>");
                out.println("</TABLE></center>");

                out.println("<br><p>The Chi square scores for co-occurrence of domains that are present " +
                        "in " + p1_Name + " and " + p2_Name + " are listed below.</p>");

                out.println("<CENTER><TABLE border=1 class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<TR>" +
                            "<TH colspan=2>Domain 1</TH>" + 
                            "<TH colspan=2>Domain 2</TH>" +
                            "<TH>Chi Square</TH>" +
                            "</TR>");
                
                for (int i=0; i<motifScores.size(); i++) {
                    String[] s = (String[])motifScores.get(i);
                    //out1.println(s[0] + "\t" + s[1] + "\t" + s[2] + "\t" + s[3]);
                    out.println("<TR>");

                    if (p1M.contains(s[0])==true && p2M.contains(s[0])==true) {
                        if (p1M.contains(s[2])==true && p2M.contains(s[2])==true) {
                            out.println("<TD BGCOLOR=#66FF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[0] + "\" title=\"Link to InterPro\">" + s[0] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66FF77>" + s[1] + "</TD>");
                            out.println("<TD BGCOLOR=#66FF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[2] + "\" title=\"Link to InterPro\">" + s[2] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66FF77>" + s[3] + "</TD>");
                        } else if (p1M.contains(s[2])==true) {
                            out.println("<TD BGCOLOR=#66BBEE><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[2] + "\" title=\"Link to InterPro\">" + s[2] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66BBEE>" + s[3] + "</TD>");
                            out.println("<TD BGCOLOR=#66FF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[0] + "\" title=\"Link to InterPro\">" + s[0] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66FF77>" + s[1] + "</TD>");
                        } else {
                            out.println("<TD BGCOLOR=#66FF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[0] + "\" title=\"Link to InterPro\">" + s[0] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66FF77>" + s[1] + "</TD>");
                            out.println("<TD BGCOLOR=#FFFF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[2] + "\" title=\"Link to InterPro\">" + s[2] + "</a></TD>");
                            out.println("<TD BGCOLOR=#FFFF77>" + s[3] + "</TD>");
                        }

                    } else if (p1M.contains(s[0])==false) {
                        if (p2M.contains(s[2])==true) {
                            out.println("<TD BGCOLOR=#66FF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[2] + "\" title=\"Link to InterPro\">" + s[2] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66FF77>" + s[3] + "</TD>");
                        } else {
                            out.println("<TD BGCOLOR=#66BBEE><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[2] + "\" title=\"Link to InterPro\">" + s[2] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66BBEE>" + s[3] + "</TD>");
                        }
                        out.println("<TD BGCOLOR=#FFFF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[0] + "\" title=\"Link to InterPro\">" + s[0] + "</a></TD>");
                        out.println("<TD BGCOLOR=#FFFF77>" + s[1] + "</TD>");
                    } else {
                        out.println("<TD BGCOLOR=#66BBEE><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[0] + "\" title=\"Link to InterPro\">" + s[0] + "</a></TD>");
                        out.println("<TD BGCOLOR=#66BBEE>" + s[1] + "</TD>");
                        if (p1M.contains(s[2])==true) {
                            out.println("<TD BGCOLOR=#66FF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[2] + "\" title=\"Link to InterPro\">" + s[2] + "</a></TD>");
                            out.println("<TD BGCOLOR=#66FF77>" + s[3] + "</TD>");
                        } else {
                            out.println("<TD BGCOLOR=#FFFF77><a href=\"http://www.ebi.ac.uk/interpro/ISearch?query=" + s[2] + "\" title=\"Link to InterPro\">" + s[2] + "</a></TD>");
                            out.println("<TD BGCOLOR=#FFFF77>" + s[3] + "</TD>");
                        }
                    }




                    /*if (p1M.contains(s[0])==true && p2M.contains(s[0])==true) {
                        out.println("<TD BGCOLOR=#66FF77>" + s[0] + "</TD>");
                    } else if (p1M.contains(s[0])==true && p2M.contains(s[0])==false) {
                        out.println("<TD BGCOLOR=#66BBEE>" + s[0] + "</TD>");
                    } else {
                        out.println("<TD BGCOLOR=#FFFF77>" + s[0] + "</TD>");
                    }
                    if (p1M.contains(s[1])==true && p2M.contains(s[1])==true) {
                        out.println("<TD BGCOLOR=#66FF77>" + s[1] + "</TD>");
                    } else if (p1M.contains(s[1])==true && p2M.contains(s[1])==false) {
                        out.println("<TD BGCOLOR=#66BBEE>" + s[1] + "</TD>");
                    } else {
                        out.println("<TD BGCOLOR=#FFFF77>" + s[1] + "</TD>");
                    }*/
                    out.println("<TD>" + s[4] + "</TD>");
                    out.println("</TR>");
                }
                out.println("</TABLE></CENTER>");

                out.print("<P>The background colour of the table refers to:<UL>" +
                        "<font color=#66BBEE><LI> <B>Blue</B></FONT> Domain is only present in " + p1_Name + "" +
                        "<font color=#FFFF00><LI> <B>Yellow</B></FONT> Domain is only present in " + p2_Name + "" +
                        "<font color=#33BB00><LI> <B>Green</B></FONT> Domain is present in both " + p1_Name + " and " + p2_Name +
                        "</UL></P>");

            } else {
                    out.println("No domains were used in calculating likelihood of interaction");
            }
            out.println("</TD>");
            out.println("<TD rowspan=\"3\" BGCOLOR=#EEEEFF>" + combLR + "</TD>");
            out.println("</TR>");


            // p1_PTM
            // p2_PTM
            out.println("<TR>");
            out.println("<TD BGCOLOR=#EEEEFF><A href=HelpDoc.jsp#e>Post-translational Modifications</A></TD>");
            out.println("<TD BGCOLOR=#EEEEFF>");
            if (p1_PTM.size()>0 || p2_PTM.size()>0) {
                out.println("<P>Protein: " + p1_Name + "</P>");
                out.println("<CENTER><TABLE border=1 class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<TR>" +
                            "<TH>PTM</TH>" + 
                            "<TH>Residue</TH>" +
                            "<TH>Reference</TH>" +
                            "</TR>");
                for (int i=0; i<p1_PTM.size(); i++) {
                    String[] ptm = (String[])p1_PTM.get(i);
                    out.println("<TR>");
                    out.println("<TD>" + ptm[0] + "</TD>");
                    out.println("<TD>" + ptm[1] + "</TD>");
                    if (ptm[2].compareTo("NULL") == 0) {
                        out.println("<TD><A href=http://www.hprd.org/protein/" + p1_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    } else {
                        out.println("<TD><A HREF=\"http://www.ncbi.nlm.nih.gov/pubmed/" + ptm[2] + "\"  title=\"Link to PubMed\">PubMed</A>, <A href=http://www.hprd.org/protein/" + p1_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    }
                    out.println("</TR>");
                }
                out.println("</TABLE></CENTER>");

                out.println("<HR>");

                out.println("<P>Protein: " + p2_Name + "</P>");	
                out.println("<CENTER><TABLE border=1 class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<TR>" +
                            "<TH>PTM</TH>" + 
                            "<TH>Residue</TH>" +
                            "<TH>Reference</TH>" +
                            "</TR>");
                for (int i=0; i<p2_PTM.size(); i++) {
                    String[] ptm = (String[])p2_PTM.get(i);
                    out.println("<TR>");
                    out.println("<TD>" + ptm[0] + "</TD>");
                    out.println("<TD>" + ptm[1] + "</TD>");
                    if (ptm[2].compareTo("NULL") == 0) {
                        out.println("<TD><A href=http://www.hprd.org/protein/" + p2_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    } else {
                        out.println("<TD><A HREF=\"http://www.ncbi.nlm.nih.gov/pubmed/" + ptm[2] + "\"  title=\"Link to PubMed\">PubMed</A>, <A href=http://www.hprd.org/protein/" + p2_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    }
                    out.println("</TR>");
                }
                out.println("</TABLE></CENTER>");

            } else {
                out.println("No PTMs were used in calculating likelihood of interaction");
            }
            out.println("</TD>");
            out.println("</TR>");

            out.println("<TR>");
            out.println("<TD BGCOLOR=#EEEEFF><A href=HelpDoc.jsp#e>Localisation</A></TD>");
            out.println("<TD BGCOLOR=#EEEEFF>");
            if (p1_Local.size()>0) {
                out.println("<P>Protein: " + p1_Name + "</P>");	
                out.println("<CENTER><TABLE border=1 class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<TR>" +
                            "<TH>Localisation</TH>" + 
                            "<TH>Reference</TH>" +
                            "</TR>");
                //out.println()
                for (int i=0; i<p1_Local.size(); i++) {
                    String[] loc = (String[])p1_Local.get(i);
                    out.println("<TR>");
                    out.println("<TD>" + loc[0] + "</TD>");
                    if (loc[1] != null && loc[1].compareTo("NULL") == 0) {
                        out.println("<TD><A href=http://www.hprd.org/protein/" + p1_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    } else if (loc[1]==null) {
                        out.println("<TD><A href=http://www.hprd.org/protein/" + p1_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    } else {
                        out.println("<TD><A HREF=\"http://www.ncbi.nlm.nih.gov/pubmed/" + loc[1] + "\"  title=\"Link to PubMed\">PubMed</A>, <A href=http://www.hprd.org/protein/" + p1_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    }
                    out.println("</TR>");
                }
                out.println("</TABLE></CENTER>");
            } else {
                out.println("No localisation data was used in calculating likelihood of interaction");
            }
            
            out.println("<hr>");
            
            out.println("<P>Protein: " + p2_Name + "</P>");	
            if (p2_Local.size()>0) {
                out.println("<CENTER><TABLE border=1 class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<TR>" +
                            "<TH>Localisation</TH>" + 
                            "<TH>Reference</TH>" +
                            "</TR>");
                for (int i=0; i<p2_Local.size(); i++) {
                    String[] loc = (String[])p2_Local.get(i);
                    out.println("<TR>");
                    out.println("<TD>" + loc[0] + "</TD>");
                    if (loc[1] != null && loc[1].compareTo("NULL")==0) {
                        out.println("<TD><A href=http://www.hprd.org/protein/" + p2_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    } else if (loc[1]==null) {
                        out.println("<TD><A href=http://www.hprd.org/protein/" + p2_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    } else {
                        out.println("Error 2");
                        out.println("<TD><A HREF=\"http://www.ncbi.nlm.nih.gov/pubmed/" + loc[1] + "\"  title=\"Link to PubMed\">PubMed</A>, <A href=http://www.hprd.org/protein/" + p2_HPRD + " title=\"Link to HPRD\">HPRD</A></TD>");
                    }
                    out.println("</TR>");
                }
                out.println("</TABLE></CENTER>");
            } else {
                out.println("No localisation data was used in calculating likelihood of interaction");
            }
            out.println("</TD>");
        } else {
            out.println("<TD BGCOLOR=#EEEEFF>Domains</TD>");
            out.println("<TD BGCOLOR=#EEEEFF>No domains were used in calculating likelihood of interaction</TD>");
            out.println("<TD rowspan=\"3\" BGCOLOR=#EEEEFF>N/A</TD>");
            out.println("</TR><TR><TD BGCOLOR=#EEEEFF>Post-translational Modifications</TD>");
            out.println("<TD BGCOLOR=#EEEEFF>No PTMs were used in calculating likelihood of interaction</TD>");
            out.println("</TR><TR><TD BGCOLOR=#EEEEFF>Localisation</TD>");
            out.println("<TD BGCOLOR=#EEEEFF>No localisation data was used in calculating likelihood of interaction</TD>");
        }
        
        out.println("</TR>");
        
        
        out.println("<TR>");
        out.println("<TD><A href=HelpDoc.jsp#e>Transitive Score</A></TD>");
        out.println("<TD>");
        if (!common_Int.isEmpty() && common_Int.size()>0 && !transLR.equals("N/A")) {
            out.print("<P>");
            out.print("The common interactors between " + p1_Name + " and " + p2_Name + " that are considered ");
            out.print("by the Transitive module are listed below.");
            out.print("</P><P>");
            out.print("The Scores listed are the values used by the transitive ");
            out.print("module to calculate the final interaction Score between " + p1_Name + " and");
            out.print(p2_Name + ".   The values listed are therefore not the final Score ");
            out.print("value for the listed interactions.");
            out.print("</P>");
            
            out.println("<P>With a Score value &ge;0.025 , " + p1_Name + " has " + p1_Bridge.size() + " " +
                    "interactors and " + p2_Name + " has " + p2_Bridge.size() + " interactors " +
                    "of which there are " + common_Int.size() + " common interactors.</P>");
            
            out.println("<CENTER><TABLE border=1 class=\"table table-sm table-bordered table-striped pips-data-table\">");
            out.println("<TR>" +
                        "<TH>Common Interactor</TH>" +
                        "<TH>Name of Common Interactor</TH>" +
                        "<TH>Score for " + p1_Name + "-Interactor (<A HREF=\"help-score.jsp\" TITLE=\"Description of likelihood Score.\">?</A>)</TH>" + 
                        "<TH>Score for " + p2_Name + "-Interactor (<A HREF=\"help-score.jsp\" TITLE=\"Description of likelihood Score.\">?</A>)</TH>" + 
                        "</TR>");
            for (int i=0; i<common_Int.size(); i++) {
                String interactor = (String)common_Int.get(i);
                //out.println(commonHash.size());
                String[] c = (String[])commonHash.get(interactor);
                String concatInt = "";
                
                out.println("<TR>");
                out.println("<TD><A href=Identifier.jsp?ID="+interactor+"&Interactions="+Interactions+"&LR="+usrLR+"&modules="+modules+" title=\"View Protein Details\">" + c[0] + "</A></TD>");
                out.println("<TD>" + c[4] + "</TD>");
                for (int j=0; j<c[1].length(); j++) {
                    if (c[1].charAt(j)!=',') {
                        concatInt = concatInt + c[1].charAt(j);
                    }
                }
                out.println("<TD align=right>" + concatInt + "</TD>");
                concatInt = "";
                for (int j=0; j<c[2].length(); j++) {
                    if (c[2].charAt(j)!=',') {
                        concatInt = concatInt + c[2].charAt(j);
                    }
                }
                out.println("<TD align=right>" + concatInt + "</TD>");
                out.println("</TR>");
            }
            out.println("</TABLE></CENTER>");
            out.println("</TD>");
            out.println("<TD>" + transLR + "</TD>");
            out.println("</TR>");
        } else {
            out.println("No Transitive data was used in the prediction of this interaction.</TD>");
            out.println("<TD>N/A</TD>");
            out.println("</TR>");
        }
        
        
        out.println("<TR>");
        out.println("<TD BGCOLOR=#EEEEFF><B>Total Score</B></TD>");
        out.println("<TD BGCOLOR=#EEEEFF></TD>");
        out.println("<TD BGCOLOR=#EEEEFF><B>" + totalLR + "</B></TD>");
        out.println("</TR>");
        
        out.println("</TABLE>");
        //out1.close();
        statement.close();
        connection.close();
        
    
    } catch (SQLException msg) {
        out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
    } catch (Exception e) {
        out.println("Exception: " + e.getMessage() + "\n" + e.getLocalizedMessage() + "\n" + e.toString());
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
        </div>
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
