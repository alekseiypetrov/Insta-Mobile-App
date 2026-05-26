import Foundation

protocol Service {}

extension Service {
    func checkResponse(fromRequest response: URLResponse) throws -> Int {
        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }
        return httpResponse.statusCode
    }
    
    var basedDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}
