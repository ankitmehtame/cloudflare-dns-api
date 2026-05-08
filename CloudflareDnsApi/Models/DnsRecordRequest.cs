namespace CloudflareDnsApi.Models;

public record DnsRecordRequest
{
    public DnsRecordType Type { get; init; }

    public string? Name { get; init; }

    public string? Content { get; init; }

    public int Ttl { get; init; }

    public bool Proxied { get; init; } = false;

    public string? Comment { get; init; }

    public Dictionary<string, string>? Tags { get; init; }

    public Dictionary<string, object>? Meta { get; init; }
};