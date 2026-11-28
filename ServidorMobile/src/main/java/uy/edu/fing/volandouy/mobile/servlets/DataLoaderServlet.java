package uy.edu.fing.volandouy.mobile.servlets;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import uy.edu.fing.volandouy.webservices.DataLoaderService;

@WebServlet("/DataLoaderServlet")
public class DataLoaderServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	public DataLoaderServlet() {
		super();
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		try {
			DataLoaderService serviceImplementacion = WebServiceAdapter.getService(DataLoaderService.class, "DataLoaderService");
			serviceImplementacion.cargarDatos("");
			request.setAttribute("datosCargados", true);
			request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);

		} catch (Exception e) {
			throw new ServletException("Error al cargar los datos de ejemplo", e);
		}
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		this.doPost(request, response);
	}

}
