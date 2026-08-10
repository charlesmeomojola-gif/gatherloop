# GatherLoop Static Website Infrastructure

## Note to Founder: Architectural Choice

A traditional Virtual Machine with Nginx is an unnecessary operational risk for an event site with heavy traffic spikes.
Under sudden traffic load, a single server exhausts CPU and RAM, resulting in server crashes.
Over-provisioning servers to survive traffic spikes leads to expensive, wasted idle compute costs.

Using Cloud Object Storage (Blob Static Site Hosting) provides serverless, automatic scaling capable of handling high concurrent traffic without server maintenance or baseline compute expenses.
