pub mod enums;
mod utils;

// platform features
mod charge_limit;
mod epp_policy;
pub mod platform_profile; //get current profile
mod throttle_policy;

use crate::vendor::asus::platform::charge_limit::create_asus_platform_charge_limit_actor;
use crate::vendor::asus::platform::epp_policy::create_asus_platform_epp_policy_actor;
use crate::vendor::asus::platform::platform_profile::create_asus_platform_profile_actor;
use crate::vendor::asus::platform::throttle_policy::create_asus_platform_throttle_policy_actor;
use rog_platform::platform::Properties;
use tokio::spawn;

pub async fn create_asus_platform_actors() {
    let supported_properties = utils::get_supported_properties().await;
    rinf::debug_print!(
        "[asus platform] supported properties: {:?}",
        supported_properties
    );
    // Load actors based on supported properties
    if let Ok(supported_properties) = supported_properties {
        for property in supported_properties {
            match property {
                Properties::ChargeControlEndThreshold => {
                    // Actor charge limit
                    spawn(create_asus_platform_charge_limit_actor());
                }
                Properties::ThrottlePolicy => {
                    // Actor platform profile
                    spawn(create_asus_platform_profile_actor());
                    // Actor throttle policy
                    spawn(create_asus_platform_throttle_policy_actor());
                    // Actor EPP policy
                    spawn(create_asus_platform_epp_policy_actor());
                }
                _ => {}
            }
        }
    }
}
