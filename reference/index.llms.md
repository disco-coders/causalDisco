# Function reference

## Overview

Package overview

[`causalDisco`](causalDisco-package.qmd) [`causalDisco-package`](causalDisco-package.qmd)  
causalDisco: Causal Discovery in R

## Causal Discovery Interface

High-level interface for running causal discovery.

[`disco()`](disco.qmd)  
Perform Causal Discovery

[`knowledge()`](knowledge.qmd)  
Define Background Knowledge

## Causal Discovery Algorithms

Core search algorithms implemented or wrapped by causalDisco.

[`boss()`](boss.qmd)  
BOSS Algorithm for Causal Discovery

[`boss_fci()`](boss_fci.qmd)  
BOSS-FCI Algorithm for Causal Discovery

[`fci()`](fci.qmd)  
FCI Algorithm for Causal Discovery

[`ges()`](ges.qmd)  
GES Algorithm for Causal Discovery

[`gfci()`](gfci.qmd)  
GFCI Algorithm for Causal Discovery

[`grasp()`](grasp.qmd)  
GRaSP Algorithm for Causal Discovery

[`grasp_fci()`](grasp_fci.qmd)  
GRaSP-FCI Algorithm for Causal Discovery

[`gs()`](../reference/gs.llms.md)  
GS Algorithm for Causal Discovery

[`iamb()`](iamb-family.qmd) [`iamb_fdr()`](iamb-family.qmd) [`fast_iamb()`](iamb-family.qmd) [`inter_iamb()`](iamb-family.qmd) deprecated  
IAMB Family of Causal Discovery Algorithms

[`pc()`](pc.qmd)  
PC Algorithm for Causal Discovery

[`rfci()`](rfci.qmd)  
RFCI Algorithm for Causal Discovery

[`sp_fci()`](sp_fci.qmd)  
SP-FCI Algorithm for Causal Discovery

[`tfci()`](tfci.qmd)  
TFCI Algorithm for Causal Discovery

[`tges()`](tges.qmd)  
TGES Algorithm for Causal Discovery

[`tpc()`](tpc.qmd)  
TPC Algorithm for Causal Discovery

## R6 Classes

[`BnlearnDiscovery`](BnlearnDiscovery.qmd)  
R6 Interface to bnlearn Search Algorithms

[`CausalDiscoDiscovery`](CausalDiscoDiscovery.qmd)  
R6 Interface to causalDisco Search Algorithms

[`PcalgDiscovery`](PcalgDiscovery.qmd)  
R6 Interface to pcalg Search Algorithms

[`TetradDiscovery`](TetradDiscovery.qmd)  
R6 Interface to Tetrad Search Algorithms

## Setup for Tetrad Engine

Functions for installing and verifying the Tetrad Java backend.

[`install_tetrad()`](install_tetrad.qmd)  
Install Tetrad GUI

[`verify_tetrad()`](../reference/verify_tetrad.llms.md)  
Check Tetrad Installation

## causalDisco Algorithm Run Functions

Low-level functions that execute causalDisco search algorithms and detail their parameters.

[`tfci_run()`](../reference/tfci_run.llms.md)  
Run the TFCI Algorithm for Causal Discovery

[`tges_run()`](tges_run.qmd)  
Run the TGES Algorithm for Causal Discovery

[`tpc_run()`](tpc_run.qmd)  
Run the TPC Algorithm for Causal Discovery

## Tests for TPC

Test functions implemented for use in the TPC algorithm.

[`cor_test()`](cor_test.qmd)  
Test for Vanishing Partial Correlations

[`reg_test()`](reg_test.qmd)  
Regression-based Information Loss Test

## Simulation

[`sim_dag()`](sim_dag.qmd)  
Simulate a Random DAG

[`sim_data()`](sim_data.qmd)  
Generate Synthetic Data from a Linear Gaussian DAG

## Example Datasets

Small simulated datasets to illustrate causalDisco workflows.

[`cat_data`](cat_data.qmd)  
Simulated Categorical Data

[`cat_data_mcar`](../reference/cat_data_mcar.llms.md)  
Simulated Categorical Data with MCAR

[`cat_ord_data`](cat_ord_data.qmd)  
Simulated Ordered Categorical Data

[`mix_data`](mix_data.qmd)  
Simulated Mixed Data

[`nlsy97`](nlsy97.qmd)  
US National Longitudinal Survey of Youth 1997

[`num_data`](../reference/num_data.llms.md)  
Simulated Numerical Data

[`num_data_latent`](num_data_latent.qmd)  
Simulated Numerical Data with Latent Variable

[`tpc_example`](../reference/tpc_example.llms.md)  
Simulated Life-Course Data

## Printing, Summarizing, and Plotting Objects

[`print(`*`<Disco>`*`)`](../reference/print.Disco.llms.md)  
Print a Disco Object

[`print(`*`<Knowledge>`*`)`](print.Knowledge.qmd)  
Print a Knowledge Object

[`summary(`*`<Disco>`*`)`](summary.Disco.qmd) deprecated  
Summarize a Disco Object

[`summary(`*`<Knowledge>`*`)`](summary.Knowledge.qmd) deprecated  
Summarize a Knowledge Object

[`plot(`*`<Disco>`*`)`](plot.Disco.qmd)  
Plot a Disco Object

[`plot(`*`<Knowledge>`*`)`](../reference/plot.Knowledge.llms.md)  
Plot a Knowledge Object

[`plot`](plot.qmd)  
Plot Method for causalDisco Objects

[`make_tikz()`](../reference/make_tikz.llms.md)  
Generate TikZ Code from a Causal Graph

## Graph Metrics

[`confusion()`](../reference/confusion.llms.md)  
Confusion Matrix

[`evaluate()`](../reference/evaluate.llms.md)  
Evaluate Causal Graph Estimates

[`f1_score()`](f1_score.qmd)  
F1 score

[`false_omission_rate()`](false_omission_rate.qmd)  
False Omission Rate

[`fdr()`](../reference/fdr.llms.md)  
False Discovery Rate

[`g1_score()`](g1_score.qmd)  
G1 score

[`npv()`](npv.qmd)  
Negative Predictive Value

[`precision()`](precision.qmd)  
Precision

[`recall()`](recall.qmd)  
Recall

[`specificity()`](../reference/specificity.llms.md)  
Specificity

[`reexports`](../reference/reexports.llms.md) [`shd`](../reference/reexports.llms.md) [`hd`](../reference/reexports.llms.md) [`aid`](../reference/reexports.llms.md)  
Objects exported from other packages

## Knowledge helpers

[`add_exogenous()`](add_exogenous.qmd) [`add_exo()`](add_exogenous.qmd)  
Add Exogenous Variables to Knowledge

[`add_tier()`](add_tier.qmd)  
Add a Tier to Knowledge

[`add_to_tier()`](../reference/add_to_tier.llms.md)  
Add Variables to a Tier in Knowledge

[`add_vars()`](add_vars.qmd)  
Add Variables to Knowledge

[`as_bnlearn_knowledge()`](as_bnlearn_knowledge.qmd)  
Convert Knowledge to bnlearn Knowledge

[`as_pcalg_constraints()`](as_pcalg_constraints.qmd)  
Convert Knowledge to pcalg Knowledge

[`as_tetrad_knowledge()`](../reference/as_tetrad_knowledge.llms.md)  
Convert Knowledge to Tetrad Knowledge

[`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.qmd)  
Convert Tiered Knowledge to Forbidden Knowledge

[`deparse_knowledge()`](deparse_knowledge.qmd)  
Deparse a Knowledge Object into Knowledge DSL Code

[`forbid_edge()`](forbid_edge.qmd)  
Add Forbidden Edges to Knowledge

[`get_tiers()`](../reference/get_tiers.llms.md)  
Get Tiers from Knowledge

[`knowledge()`](knowledge.qmd)  
Define Background Knowledge

[`knowledge_to_caugi()`](knowledge_to_caugi.qmd)  
Convert Knowledge to Caugi

[`` `+`( ``*`<Knowledge>`*`)`](plus-.Knowledge.qmd)  
Merge Knowledge Objects

[`remove_edge()`](../reference/remove_edge.llms.md)  
Remove an Edge from Knowledge

[`remove_tiers()`](remove_tiers.qmd)  
Remove Tiers from Knowledge

[`remove_vars()`](remove_vars.qmd)  
Remove Variables from Knowledge

[`reorder_tiers()`](reorder_tiers.qmd)  
Reorder Tiers in Knowledge

[`reposition_tier()`](../reference/reposition_tier.llms.md)  
Move a Tier Relative to Another in Knowledge

[`require_edge()`](require_edge.qmd)  
Add Required Edges to Knowledge

[`seq_tiers()`](seq_tiers.qmd)  
Generate a Bundle of Tier–Variable Formulas

[`set_knowledge()`](set_knowledge.qmd)  
Set Background Knowledge to Disco Method

[`set_max_lag()`](../reference/set_max_lag.llms.md)  
Set a Maximum Tier Lag on Knowledge

[`unfreeze()`](unfreeze.qmd)  
Unfreeze a Knowledge Object.

## Extend causalDisco

Functions for extending causalDisco with new algorithms from the available engines.

[`as_disco()`](as_disco.qmd)  
Wrap a Graph as a Disco Object

[`distribute_engine_args()`](distribute_engine_args.qmd)  
Distribute and Validate Engine Arguments

[`list_registered_engines()`](list_registered_engines.qmd)  
List Registered Engines

[`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.qmd)  
List Registered Tetrad Algorithms

[`make_method()`](../reference/make_method.llms.md) experimental  
Create a Custom Causal Discovery Method

[`make_runner()`](make_runner.qmd) experimental  
Create a Custom Runner for a Causal Discovery Algorithm

[`new_disco_method()`](new_disco_method.qmd)  
Add a New causalDisco Method

[`register_engine()`](register_engine.qmd)  
Register a New Engine

[`register_tetrad_algorithm()`](register_tetrad_algorithm.qmd)  
Register a New Tetrad Algorithm

[`reset_engine_registry()`](reset_engine_registry.qmd)  
Reset the Engine Registry

[`reset_tetrad_alg_registry()`](../reference/reset_tetrad_alg_registry.llms.md)  
Reset the Tetrad Algorithm Registry
