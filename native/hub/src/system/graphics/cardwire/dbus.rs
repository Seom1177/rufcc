use zbus::{Proxy, connection::Connection};

pub type GpuRow = (u32, String, String, String, bool, bool);

#[derive(Clone)]
pub struct DaemonClient {
    proxy: Proxy<'static>,
}

impl DaemonClient {
    pub async fn connect() -> zbus::Result<Self> {
        let connection = Connection::system().await?;
        let proxy = Proxy::new_owned(
            connection,
            "com.github.luytan.cardwire",
            "/com/github/luytan/cardwire",
            "com.github.luytan.cardwire",
        )
        .await?;

        Ok(Self { proxy })
    }

    pub async fn set_mode(&self, mode: &str) -> zbus::Result<()> {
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
