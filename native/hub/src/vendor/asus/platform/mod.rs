pub mod enums;
pub mod utils;

// platform features
mod charge_limit;
mod epp_policy;
mod platform_profile;
mod throttle_policy;

use crate::vendor::asus::platform::charge_limit::create_asus_platform_charge_limit_actor;
use crate::vendor::asus::platform::epp_policy::create_asus_platform_epp_policy_actor;
use crate::vendor::asus::platform::platform_profile::create_asus_platform_profile_actor;
use crate::vendor::asus::platform::throttle_policy::create_asus_platform_throttle_policy_actor;
use tokio::spawn;

pub async fn create_asus_platform_actors() {
    // TODO: Check features compability before creating actors
    // Actor charge limit
    spawn(create_asus_platform_charge_limit_actor());
    // Actor EPP policy
    spawn(create_asus_platform_epp_policy_actor());
    // Actor throttle policy
    spawn(create_asus_platform_throttle_policy_actor());
    // Actor platform profile
    spawn(create_asus_platform_profile_actor());
}
