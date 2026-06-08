import Foundation

/// Production network implementation of JobServiceProtocol.
/// Connects to a real REST API. Swap in via DependencyContainer when backend is ready.
final class NetworkJobService: JobServiceProtocol {
    
    // MARK: - Configuration
    
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = {
            let d = JSONDecoder()
            d.keyDecodingStrategy = .convertFromSnakeCase
            d.dateDecodingStrategy = .iso8601
            return d
        }()
    }
    
    // MARK: - JobServiceProtocol
    
    func fetchJobs(query: SearchQuery, sort: SortOption) async throws -> [Job] {
        var components = URLComponents(url: baseURL.appendingPathComponent("jobs"), resolvingAgainstBaseURL: false)!
        var queryItems: [URLQueryItem] = []
        
        if !query.text.isEmpty { queryItems.append(URLQueryItem(name: "q", value: query.text)) }
        if let type = query.jobType { queryItems.append(URLQueryItem(name: "type", value: type.rawValue)) }
        if let level = query.experienceLevel { queryItems.append(URLQueryItem(name: "level", value: level.rawValue)) }
        if query.isRemoteOnly { queryItems.append(URLQueryItem(name: "remote", value: "true")) }
        queryItems.append(URLQueryItem(name: "sort", value: sort.rawValue))
        
        components.queryItems = queryItems.isEmpty ? nil : queryItems
        
        let request = URLRequest(url: components.url!)
        return try await fetch([Job].self, from: request)
    }
    
    func fetchJob(id: String) async throws -> Job {
        let url = baseURL.appendingPathComponent("jobs/\(id)")
        let request = URLRequest(url: url)
        return try await fetch(Job.self, from: request)
    }
    
    func fetchFeaturedJobs() async throws -> [Job] {
        let url = baseURL.appendingPathComponent("jobs/featured")
        let request = URLRequest(url: url)
        return try await fetch([Job].self, from: request)
    }
    
    // MARK: - Private
    
    private func fetch<T: Decodable>(_ type: T.Type, from request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.networkUnavailable
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw AppError.decodingFailed
            }
        case 404:
            throw AppError.notFound
        default:
            throw AppError.serverError(httpResponse.statusCode)
        }
    }
}
