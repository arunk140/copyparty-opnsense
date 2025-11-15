<script type="text/javascript">
    $( document ).ready(function() {
        // Load data from our API into the form
        mapDataToFormUI({'frm_GeneralSettings':"/api/copyparty/settings/get"}).done(function() {
            // After data is loaded, check the service status
            updateServiceStatus();
        });

        // Link save button to API set action
        $("#saveAct").click(function(){
            saveFormToEndpoint("/api/copyparty/settings/set", 'frm_GeneralSettings', function() {
                // After saving, generate the new config file
                ajaxCall("/api/copyparty/service/reload", {}, function(data, status) {
                    // And finally, restart the service if it's enabled
                    ajaxCall("/api/copyparty/settings/get", {}, function(data, status) {
                        if (data.copyparty.general.Enabled === "1") {
                            ajaxCall("/api/copyparty/service/stop", {}, function() {
                                ajaxCall("/api/copyparty/service/start", {}, function() {
                                    updateServiceStatus();
                                });
                            });
                        } else {
                           ajaxCall("/api/copyparty/service/stop", {}, function() {
                                updateServiceStatus();
                            });
                        }
                    });
                });
            });
        });

        // Handler for the service status button/indicator
        function updateServiceStatus() {
            ajaxCall("/api/copyparty/service/status", {}, function(data, status) {
                if (data && data.status === 'running') {
                    $("#service_status_indicator")
                        .removeClass("fa-play-circle text-success fa-stop-circle text-danger")
                        .addClass("fa-play-circle text-success");
                    $("#service_status_text").text("Running");
                } else {
                    $("#service_status_indicator")
                        .removeClass("fa-play-circle text-success fa-stop-circle text-danger")
                        .addClass("fa-stop-circle text-danger");
                    $("#service_status_text").text("Stopped");
                }
            });
        }

        // Action buttons
        $("#startAct").click(() => {
            ajaxCall("/api/copyparty/service/start", {}, () => { setTimeout(updateServiceStatus, 500); });
        });
        $("#stopAct").click(() => {
            ajaxCall("/api/copyparty/service/stop", {}, () => { setTimeout(updateServiceStatus, 500); });
        });

        // Check status every 10 seconds
        setInterval(updateServiceStatus, 10000);
    });
</script>

<div class="content-box">
    <div class="col-md-12">
        <div class="pull-right">
            <strong>{{ lang._('Service Status') }}:</strong>
            <i id="service_status_indicator" class="fa fa-spinner fa-pulse" aria-hidden="true"></i>
            <span id="service_status_text">Unknown</span>
            &nbsp;
            <button class="btn btn-default" id="startAct" type="button">{{ lang._('Start') }}</button>
            <button class="btn btn-default" id="stopAct" type="button">{{ lang._('Stop') }}</button>
        </div>
    </div>

    <div class="col-md-12">
        <hr/>
        {{ partial("layout_partials/base_form",['fields':generalForm,'id':'frm_GeneralSettings'])}}
    </div>

    <div class="col-md-12">
        <hr/>
        <button class="btn btn-primary" id="saveAct" type="button"><b>{{ lang._('Save') }}</b></button>
    </div>
</div>

