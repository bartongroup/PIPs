
package wwwpipsWS.jaxws;

import javax.xml.bind.annotation.XmlAccessType;
import javax.xml.bind.annotation.XmlAccessorType;
import javax.xml.bind.annotation.XmlElement;
import javax.xml.bind.annotation.XmlRootElement;
import javax.xml.bind.annotation.XmlType;

@XmlRootElement(name = "growGraph", namespace = "http://wwwpipsWS/")
@XmlAccessorType(XmlAccessType.FIELD)
@XmlType(name = "growGraph", namespace = "http://wwwpipsWS/", propOrder = {
    "p",
    "lr"
})
public class GrowGraph {

    @XmlElement(name = "p", namespace = "")
    private int p;
    @XmlElement(name = "lr", namespace = "")
    private int lr;

    /**
     * 
     * @return
     *     returns int
     */
    public int getP() {
        return this.p;
    }

    /**
     * 
     * @param p
     *     the value for the p property
     */
    public void setP(int p) {
        this.p = p;
    }

    /**
     * 
     * @return
     *     returns int
     */
    public int getLr() {
        return this.lr;
    }

    /**
     * 
     * @param lr
     *     the value for the lr property
     */
    public void setLr(int lr) {
        this.lr = lr;
    }

}
