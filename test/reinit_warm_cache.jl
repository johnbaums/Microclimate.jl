# Warm-cache reuse must match a fresh `init` for the same inputs. Mapper pools
# one MicroCache per worker and calls reinit! between pixels; stale site /
# SolarRadiation scratch / integrator state is residual #2 in the Chortoicetes
# threaded dual.

using Microclimate
using Test
using Unitful

@testset "reinit! warm cache matches fresh init" begin
    site_a = example_site(; latitude=43.0u"°", longitude=-89.0u"°", slope=0.0u"°")
    # Distinct slope / roughness / albedo / hemisphere so a stale p.site or
    # solar scratch would change fluxes.
    site_b = example_site(; latitude=-35.0u"°", longitude=145.0u"°", slope=15.0u"°",
        aspect=90.0u"°", roughness_height=0.05u"m", albedo=0.25)

    prob_a = example_microclimate_problem(; site=site_a)
    prob_b = example_microclimate_problem(; site=site_b)

    fresh_a = solve(prob_a)
    fresh_b = solve(prob_b)

    cache = init(prob_a)
    warm_a1 = solve!(cache)
    @test ustrip.(warm_a1.soil_temperature) == ustrip.(fresh_a.soil_temperature)

    reinit!(cache, prob_b.inputs)
    warm_b = solve!(cache)
    @test ustrip.(warm_b.soil_temperature) == ustrip.(fresh_b.soil_temperature)

    reinit!(cache, prob_a.inputs)
    warm_a2 = solve!(cache)
    @test ustrip.(warm_a2.soil_temperature) == ustrip.(fresh_a.soil_temperature)

    # Sanity: the two sites actually differ, so the test isn't vacuous.
    @test ustrip.(fresh_a.soil_temperature) != ustrip.(fresh_b.soil_temperature)
end
