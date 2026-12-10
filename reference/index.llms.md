# Function reference

## Overview

Package overview

[`causalDisco`](causalDisco-package.qmd) [`causalDisco-package`](causalDisco-package.qmd)  
causalDisco: Causal Discovery in R

## Causal Discovery Interface

High-level interface for running causal discovery.

[`disco()`](../reference/disco.llms.md)  
Perform Causal Discovery

[`knowledge()`](../reference/knowledge.llms.md)  
Define Background Knowledge

## Causal Discovery Algorithms

Core search algorithms implemented or wrapped by causalDisco.

[`boss()`](../reference/boss.llms.md)  
BOSS Algorithm for Causal Discovery

[`boss_fci()`](boss_fci.qmd)  
BOSS-FCI Algorithm for Causal Discovery

[`fci()`](../reference/fci.llms.md)  
FCI Algorithm for Causal Discovery

[`ges()`](../reference/ges.llms.md)  
GES Algorithm for Causal Discovery

[`gfci()`](gfci.qmd)  
GFCI Algorithm for Causal Discovery

[`grasp()`](../reference/grasp.llms.md)  
GRaSP Algorithm for Causal Discovery

[`grasp_fci()`](grasp_fci.qmd)  
GRaSP-FCI Algorithm for Causal Discovery

[`gs()`](gs.qmd)  
GS Algorithm for Causal Discovery

[`iamb()`](iamb-family.qmd) [`iamb_fdr()`](iamb-family.qmd) [`fast_iamb()`](iamb-family.qmd) [`inter_iamb()`](iamb-family.qmd) deprecated  
IAMB Family of Causal Discovery Algorithms

[`pc()`](pc.qmd)  
PC Algorithm for Causal Discovery

[`rfci()`](rfci.qmd)  
RFCI Algorithm for Causal Discovery

[`sp_fci()`](../reference/sp_fci.llms.md)  
SP-FCI Algorithm for Causal Discovery

[`tfci()`](tfci.qmd)  
TFCI Algorithm for Causal Discovery

[`tges()`](../reference/tges.llms.md)  
TGES Algorithm for Causal Discovery

[`tpc()`](tpc.qmd)  
TPC Algorithm for Causal Discovery

## R6 Classes

[`BnlearnSearch`](BnlearnSearch.qmd)  
R6 Interface to bnlearn Search Algorithms

[`CausalDiscoSearch`](../reference/CausalDiscoSearch.llms.md)  
R6 Interface to causalDisco Search Algorithms

[`PcalgSearch`](PcalgSearch.qmd)  
R6 Interface to pcalg Search Algorithms

[`TetradSearch`](../reference/TetradSearch.llms.md)  
R6 Interface to Tetrad Search Algorithms

## Setup for Tetrad Engine

Functions for installing and verifying the Tetrad Java backend.

[`install_tetrad()`](install_tetrad.qmd)  
Install Tetrad GUI

[`verify_tetrad()`](verify_tetrad.qmd)  
Check Tetrad Installation

## causalDisco Algorithm Run Functions

Low-level functions that execute causalDisco search algorithms and detail their parameters.

[`tfci_run()`](tfci_run.qmd)  
Run the TFCI Algorithm for Causal Discovery

[`tges_run()`](tges_run.qmd)  
Run the TGES Algorithm for Causal Discovery

[`tpc_run()`](tpc_run.qmd)  
Run the TPC Algorithm for Causal Discovery

## Tests for TPC

Test functions implemented for use in the TPC algorithm.

[`cor_test()`](../reference/cor_test.llms.md)  
Test for Vanishing Partial Correlations

[`reg_test()`](../reference/reg_test.llms.md)  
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

[`cat_data_mcar`](cat_data_mcar.qmd)  
Simulated Categorical Data with MCAR

[`cat_ord_data`](cat_ord_data.qmd)  
Simulated Ordered Categorical Data

[`mix_data`](mix_data.qmd)  
Simulated Mixed Data

[`nlsy97`](nlsy97.qmd)  
US National Longitudinal Survey of Youth 1997

[`num_data`](num_data.qmd)  
Simulated Numerical Data

[`num_data_latent`](../reference/num_data_latent.llms.md)  
Simulated Numerical Data with Latent Variable

[`tpc_example`](tpc_example.qmd)  
Simulated Life-Course Data

## Printing, Summarizing, and Plotting Objects

[`print(`*`<Disco>`*`)`](print.Disco.qmd)  
Print a Disco Object

[`print(`*`<Knowledge>`*`)`](print.Knowledge.qmd)  
Print a Knowledge Object

[`summary(`*`<Disco>`*`)`](summary.Disco.qmd) deprecated  
Summarize a Disco Object

[`summary(`*`<Knowledge>`*`)`](summary.Knowledge.qmd) deprecated  
Summarize a Knowledge Object

[`plot(`*`<Disco>`*`)`](../reference/plot.Disco.llms.md)  
Plot a Disco Object

[`plot(`*`<Knowledge>`*`)`](plot.Knowledge.qmd)  
Plot a Knowledge Object

[`plot`](plot.qmd)  
Plot Method for causalDisco Objects

[`make_tikz()`](make_tikz.qmd)  
Generate TikZ Code from a Causal Graph

## Graph Metrics

[`confusion()`](confusion.qmd)  
Confusion Matrix

[`evaluate()`](evaluate.qmd)  
Evaluate Causal Graph Estimates

[`f1_score()`](f1_score.qmd)  
F1 score

[`false_omission_rate()`](false_omission_rate.qmd)  
False Omission Rate

[`fdr()`](fdr.qmd)  
False Discovery Rate

[`g1_score()`](g1_score.qmd)  
G1 score

[`npv()`](npv.qmd)  
Negative Predictive Value

[`precision()`](../reference/precision.llms.md)  
Precision

[`recall()`](recall.qmd)  
Recall

[`specificity()`](specificity.qmd)  
Specificity

[`reexports`](../reference/reexports.llms.md) [`shd`](../reference/reexports.llms.md) [`hd`](../reference/reexports.llms.md) [`aid`](../reference/reexports.llms.md)  
Objects exported from other packages

## Knowledge helpers

[`add_exogenous()`](add_exogenous.qmd) [`add_exo()`](add_exogenous.qmd)  
Add Exogenous Variables to Knowledge

[`add_tier()`](../reference/add_tier.llms.md)  
Add a Tier to Knowledge

[`add_to_tier()`](add_to_tier.qmd)  
Add Variables to a Tier in Knowledge

[`add_vars()`](add_vars.qmd)  
Add Variables to Knowledge

[`as_bnlearn_knowledge()`](as_bnlearn_knowledge.qmd)  
Convert Knowledge to bnlearn Knowledge

[`as_pcalg_constraints()`](../reference/as_pcalg_constraints.llms.md)  
Convert Knowledge to pcalg Knowledge

[`as_tetrad_knowledge()`](as_tetrad_knowledge.qmd)  
Convert Knowledge to Tetrad Knowledge

[`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.qmd)  
Convert Tiered Knowledge to Forbidden Knowledge

[`deparse_knowledge()`](deparse_knowledge.qmd)  
Deparse a Knowledge Object into Knowledge DSL Code

[`forbid_edge()`](forbid_edge.qmd)  
Add Forbidden Edges to Knowledge

[`get_tiers()`](get_tiers.qmd)  
Get Tiers from Knowledge

[`knowledge()`](../reference/knowledge.llms.md)  
Define Background Knowledge

[`knowledge_to_caugi()`](knowledge_to_caugi.qmd)  
Convert Knowledge to Caugi

[`` `+`( ``*`<Knowledge>`*`)`](plus-.Knowledge.qmd)  
Merge Knowledge Objects

[`remove_edge()`](remove_edge.qmd)  
Remove an Edge from Knowledge

[`remove_tiers()`](remove_tiers.qmd)  
Remove Tiers from Knowledge

[`remove_vars()`](remove_vars.qmd)  
Remove Variables from Knowledge

[`reorder_tiers()`](../reference/reorder_tiers.llms.md)  
Reorder Tiers in Knowledge

[`reposition_tier()`](reposition_tier.qmd)  
Move a Tier Relative to Another in Knowledge

[`require_edge()`](require_edge.qmd)  
Add Required Edges to Knowledge

[`seq_tiers()`](../reference/seq_tiers.llms.md)  
Generate a Bundle of Tier–Variable Formulas

[`set_knowledge()`](set_knowledge.qmd)  
Set Background Knowledge to Disco Method

[`set_max_lag()`](set_max_lag.qmd)  
Set a Maximum Tier Lag on Knowledge

[`unfreeze()`](../reference/unfreeze.llms.md)  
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
