<?php
namespace OPNsense\Copyparty\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\Core\Backend;

class ServiceController extends ApiControllerBase
{
    private function runBackend($command, $params = [])
    {
        $backend = new Backend();
        $response = $backend->configdRun(implode(" ", array_merge([$command], $params)));
        return json_decode(trim($response), true);
    }

    public function startAction()
    {
        if ($this->request->isPost()) {
            return $this->runBackend("copyparty start");
        }
        return ["status" => "failed"];
    }

    public function stopAction()
    {
        if ($this->request->isPost()) {
            return $this->runBackend("copyparty stop");
        }
        return ["status" => "failed"];
    }

    public function statusAction()
    {
        return $this->runBackend("copyparty status");
    }

    public function reloadAction()
    {
        if ($this->request->isPost()) {
            $status = $this->runBackend("template reload OPNsense/Copyparty");
            if ($status !== null) {
                return ["status" => "ok"];
            }
        }
        return ["status" => "failed"];
    }
}
