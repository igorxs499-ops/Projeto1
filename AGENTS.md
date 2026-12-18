# NORDHEIM · Protocolo de desenvolvimento 1.0

Jogo autoral de ação em terceira pessoa, campanha offline, fantasia sombria nórdica. Android ARM64 primeiro e PC secundário. Português brasileiro inicial. Trabalhe no projeto Godot 4 estável com GDScript tipado e Blender. Código nativo só após perfilamento. Preserve alterações existentes e faça commits focados. Não publique nem versione segredos, saves pessoais, chaves de assinatura ou caches.

## Antes de cada componente
Pesquise na internet fontes primárias, museus e documentação da versão usada. Examine referências visuais quando autorizadas. Registre em research/ a URL, autoria, licença ou limite de uso, observação, comparação de alternativas e decisão para Android. Se a rede falhar, documente a lacuna. Separe as Eddas das invenções de Midgard. Os oito jogos de referência servem para análise crítica, nunca para extrair conteúdo ou replicar designs.

## Produção
- Arte com silhueta, escala e desgaste coerentes. Para cada modelo, crie fonte Blender editável, geometria própria, UV, materiais, GLB, LOD e colisão adequados. Avalie high poly, retopologia e baking. Inspecione ângulos, deformação, apoio dos pés e contato antes de aprovar. Marque protótipos explicitamente.
- Preserve controles por toque, teclado, mouse e controle. Garanta legibilidade, alternativas a gestos e pistas além da cor. Separe definições Resource de instâncias, valide e efetive alterações de inventário juntas. Equipamento visível e atributos devem concordar.
- Prefira Mobile e valide Compatibility. Mantenha seis perfis e consentimento explícito para adaptação. Meça CPU, GPU, memória, temperatura, energia e tempos de quadro no alvo. Teste 30 minutos no Galaxy A36 antes de afirmar estabilidade a 30 ou 60 FPS. Registre modelo, versão, cena, perfil e duração. Nunca extrapole resultados de servidor.
- Verifique persistência versionada, backup, interrupção, migração e corrupção sem sobrescrever dados de versões futuras. Não adicione dependências de rede à campanha.

## Entrega progressiva
Pesquisar, projetar, implementar, renderizar, inspecionar, testar, medir, corrigir e validar. Consulte README.md para comandos. Atualize documentação com evidências e limites por entrega. Não aprove sistemas simulados, botões sem ação, placeholders ou erros conhecidos. A fase 1 cobre fundação, perfis, medição, cena de carga, controlador, inventário e equipamentos. Valide depois uma região jogável de Midgard com aldeia, floresta, rio, montanha, masmorra, chefe, comércio, campanha e salvamento antes de expandir aos demais reinos. APK de distribuição exige validação real, revisão de licenças e assinatura própria do responsável.
