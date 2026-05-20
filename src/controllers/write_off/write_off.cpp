#include "write_off.hpp"
#include <userver/server/handlers/exceptions.hpp>

namespace inventory::controllers {

WriteOff::WriteOff(const userver::components::ComponentConfig& config,
                   const userver::components::ComponentContext& context)
    : HttpHandlerJsonBase(config, context),
      product_service_(context.FindComponent<inventory::storage::PostgresStorage>()) {}

userver::formats::json::Value WriteOff::HandleRequestJsonThrow(
    const userver::server::http::HttpRequest& /*request*/,
    const userver::formats::json::Value& json,
    userver::server::request::RequestContext& /*context*/) const {
    auto product_id = json["product_id"].As<std::string>();
    int quantity = json["quantity"].As<int>();
    bool ok = product_service_.WriteOff(product_id, quantity);
    if (!ok) {
        throw userver::server::handlers::ClientError(userver::server::handlers::ExternalBody{
            R"({"code":"conflict","message":"Insufficient stock or product not found"})"});
    }
    userver::formats::json::ValueBuilder resp;
    resp["message"] = "Product written off successfully";
    resp["product_id"] = product_id;
    // отдаём remaining quantity 0 условно, в реальном коде нужно запросить остаток
    resp["remaining_quantity"] = 0;
    return resp.ExtractValue();
}

} // namespace inventory::controllers