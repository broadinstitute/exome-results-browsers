import importlib

from data_pipeline.config import pipeline_config


def test_input_contract_covers_every_configured_gp2_input_table():
    contract_module = importlib.import_module(pipeline_config.get("GP2", "input_contract"))
    configured_input_paths = {
        option for option in pipeline_config.options("GP2") if option.startswith(("ces_", "wgs_"))
    }
    assert set(contract_module.INPUT_CONTRACT) == configured_input_paths
