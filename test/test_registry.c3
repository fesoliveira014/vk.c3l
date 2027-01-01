module vk_registry_test;

import vk;

alias Blend = fn void(vk::CommandBuffer, float*);
alias Rate = fn void(vk::CommandBuffer, vk::Extent2D*, vk::FragmentShadingRateCombinerOpKHR*);

$assert vk::AccelerationStructureInstanceKHR::size == 64;
$assert vk::AccelerationStructureMatrixMotionInstanceNV::size == 112;
$assert vk::AccelerationStructureSRTMotionInstanceNV::size == 144;
$assert vk::ClusterAccelerationStructureBuildTriangleClusterInfoNV::size == 64;
$assert vk::ClusterAccelerationStructureGeometryIndexAndGeometryFlagsNV::size == 4;
$assert vk::MicromapTriangleEXT::size == 8;
$assert vk::PhysicalDeviceDescriptorHeapFeaturesEXT::size == 24;
$assert vk::VideoDecodeVP9PictureInfoKHR::size == 48;
$assert vk::InternalHandleNV::size == uptr::size;

fn void registry_aliases_and_builders() @test {
    vk::PhysicalDeviceDescriptorHeapFeaturesEXT features = vk::physical_device_descriptor_heap_features_ext();
    assert(features.s_type == vk::StructureType.PHYSICAL_DEVICE_DESCRIPTOR_HEAP_FEATURES_EXT);
    assert(features.p_next == null);
    assert(vk::PresentGravityFlagBitsEXT.MIN_BIT_EXT == vk::PresentGravityFlagBitsKHR.MIN_BIT_KHR);
    assert((uint)vk::ComponentTypeKHR.FLOAT8_E4M3_EXT == 1000491002);

    char[3] bytes = { 1, 2, 3 };
    vk::PipelineShaderStageModuleIdentifierCreateInfoEXT info = vk::pipeline_shader_stage_module_identifier_create_info_ext();
    info.set_identifier(bytes[..]);
    assert(info.identifier_size == bytes.len && info.p_identifier == &bytes[0]);

    info.set_identifier({});
    assert(info.identifier_size == 0 && info.p_identifier == null);
}

fn void packed_instance_fields() @test {
    vk::AccelerationStructureInstanceKHR instance;
    instance.instance_custom_index = 0x123456;
    instance.mask = 0xab;
    instance.instance_shader_binding_table_record_offset = 0x234567;
    instance.flags = vk::GeometryInstanceFlagBitsKHR.FORCE_OPAQUE_BIT_KHR;

    uint* words = (uint*)&instance;
    assert(words[12] == 0xab123456u);
    assert(words[13] == 0x04234567u);
}

fn void array_parameters_pass_pointers() @test {
    Blend blend = &vk::cmd_set_blend_constants;
    vk::PFN_vkCmdSetFragmentShadingRateKHR rate = &vk::cmd_set_fragment_shading_rate_khr;
    Rate typed = rate;
    assert(blend != null && typed != null);
}
