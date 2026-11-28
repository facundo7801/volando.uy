package uy.edu.fing.volandouy.util;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class CSVReader {

	public static List<Map<String, String>> readCSV(InputStream input) throws IOException {
		List<Map<String, String>> records = new ArrayList<>();
		try (BufferedReader br = new BufferedReader(new InputStreamReader(input, StandardCharsets.UTF_8))) {
			String line;

			String[] headers = br.readLine().split(";");

			while ((line = br.readLine()) != null) {
				if (line.isEmpty()) {
					continue;
				}

				String[] values = line.split(";", -1);
				Map<String, String> record = new HashMap<>();

				for (int i = 0; i < headers.length; i++) {
					record.put(headers[i], values[i]);
				}

				records.add(record);
			}
		}
		return records;
	}
}