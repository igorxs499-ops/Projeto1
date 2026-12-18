# Orçamento móvel

Consulta para a versão 0.1 · somente estudo, sem autorização presumida de redistribuição. As observações de projeto são interpretações da equipe.

- [stable](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html)
- [gpu45](https://docs.godotengine.org/en/4.5/tutorials/performance/gpu_optimization.html)
- [performance/optimizing_3d_performance](https://docs.godotengine.org/en/4.7/tutorials/performance/optimizing_3d_performance.html)
- [performance/gpu_optimization](https://docs.godotengine.org/en/4.7/tutorials/performance/gpu_optimization.html)
- [performance](https://docs.godotengine.org/en/4.7/classes/class_performance.html)
- [multimesh](https://docs.godotengine.org/en/4.7/classes/class_multimesh.html)
- [export/exporting_for_android](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html)
- [android](https://developer.android.com/games)
- [perf](https://developer.android.com/games/optimize/adpf)
- [frames](https://developer.android.com/games/sdk/frame-pacing/)
- [agi](https://developer.android.com/agi/frame-trace/frame-profiler)

MultiMesh reduz submissões e agrupa o descarte espacial. Separar vegetação por setor. Medir intervalos reais e percentis além da média. O ADPF trata desempenho térmico sustentado e o Android GPU Inspector permite examinar quadros Vulkan. Contadores do Godot não substituem essas medições.

[Android dumpsys](https://developer.android.com/tools/dumpsys) e [páginas de 16 KB](https://developer.android.com/guide/practices/page-sizes). O ADB permite coletar perfis de memória por pacote e dados de serviços expostos pelo aparelho. O verificador de alinhamento trata bibliotecas nativas descompactadas no ZIP. Isso não cobre a execução em Android com páginas de 16 KB. Avaliar separadamente atraso de compilação e quadros lentos conforme [Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/rendering/jitter_stutter.html).
