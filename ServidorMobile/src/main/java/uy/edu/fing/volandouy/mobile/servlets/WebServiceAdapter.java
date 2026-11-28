package uy.edu.fing.volandouy.mobile.servlets;

import java.net.URL;

import javax.xml.namespace.QName;

import jakarta.xml.ws.Service;

public class WebServiceAdapter {

    public static <T> T getService(Class<T> serviceClass, String serviceName) {
        try {
            String baseURL = System.getProperty("volando.baseURL", "http://localhost:9130");
            String wsdlLocation = baseURL + "/" + serviceName + "?wsdl";
            URL wsdlURL = new URL(wsdlLocation);

            QName qName = new QName("http://volandouy.fing.edu.uy/webServices/", serviceName + "Service");
            Service service = Service.create(wsdlURL, qName);

            QName portName = new QName("http://volandouy.fing.edu.uy/webServices/", serviceName + "Port");
            return service.getPort(portName, serviceClass);

        } catch (Exception e) {
            throw new RuntimeException("Error al crear el servicio web: " + serviceName, e);
        }
    }
}
