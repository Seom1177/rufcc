use zbus::{Proxy, connection::Connection};
#[allow(dead_code, unused)]
// this should be temporal
pub type GpuRow = (u32, String, String, String, bool, bool);
#[allow(dead_code, unused)]
pub struct DaemonClient<'a> {
    proxy: Proxy<'a>,
}

#[allow(dead_code, unused)]
impl<'a> DaemonClient<'a> {
    pub async fn connect(connection: &'a Connection) -> zbus::Result<Self> {
        let proxy = zbus::Proxy::new(
            connection,
            "com.github.luytan.cardwire",
            "/com/github/luytan/cardwire",
            "com.github.luytan.cardwire",
        )
        .await?;

        Ok(Self { proxy })
    }

    pub async fn set_mode(&self, mode: &String) -> zbus::Result<()> {
        self.proxy.call("SetMode", &(mode,)).await
    }

    pub async fn get_mode(&self) -> zbus::Result<String> {
        self.proxy.call("GetMode", &()).await
    }

    pub async fn list_gpus(&self) -> zbus::Result<Vec<GpuRow>> {
        self.proxy.call("ListGpus", &()).await
    }

    pub async fn set_gpu_block(&self, id: u32, blocked: bool) -> zbus::Result<()> {
        self.proxy.call("SetGpuBlock", &(id, blocked)).await
    }
}
