//
//  WeatherManager.swift
//  Clima
//
//  Created by Zülfücan Karakuş on 12.01.2023.
//  Copyright © 2023 App Brewery. All rights reserved.
//

import Foundation
import CoreLocation

protocol WeatherManagerDelegate {
    func didUpdateWeather(_ weatherManager : WeatherManager , weather : WeatherModel)
    func didFailWithError(error: Error)
}

struct WeatherManager {
    let weatherId = "https://api.openweathermap.org/data/2.5/weather?appid=b3da0227a01df96425841a587478debd&units=metric"
    
    var delegate : WeatherManagerDelegate?
    
    func fetchWeather(cityName: String) {
        let urlStrig = "\(weatherId)&q=\(cityName)"
        performRequest(with: urlStrig)
        
    }
    
    func fetchWeather(latiute: CLLocationDegrees , longitude: CLLocationDegrees) {
        let urlString = "\(weatherId)&lat=\(latiute)&lon=\(longitude)"
        performRequest(with: urlString)
    }
    
    func performRequest(with urlString : String) {
        
        if let url = URL(string: urlString){
            
            let session = URLSession(configuration: .default)
            
            let task = session.dataTask(with: url) { data, response, error in
                if error != nil {
                    self.delegate?.didFailWithError(error: error!)
                    return
                }
                
                if let safeData = data {
                    if let weather = self.parseJSON(safeData){
                        self.delegate?.didUpdateWeather(self, weather: weather)
                    }
                }
            }
            
            task.resume()
        }
    }
    func parseJSON(_ weatherData: Data) -> WeatherModel? {
        let decoder = JSONDecoder()
        do{
            let decodedData = try decoder.decode(WeatherData.self, from: weatherData)
            let id = decodedData.weather[0].id
            let temp = decodedData.main.temp
            let name = decodedData.name
            
            let weather = WeatherModel(conditionId: id, cıtyName: name, temperature: temp)
            return weather
            
        }
        catch {
            delegate?.didFailWithError(error: error)
            return nil
            
        }
    }
    
    
    
}
