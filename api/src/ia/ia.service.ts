import { Injectable } from '@nestjs/common';
import axios from 'axios';

export interface RespuestaIA {
  tipo: string;
  peligro: string;
  prioridad: number;
  colores: string;
  probabilidadReciclaje: string;
  instruccionManejo: string;
  titulo: string;
  analisis: string;
  visualRaw: string;
}

@Injectable()
export class IaService {
  private readonly ollamaUrl = 'http://localhost:11434/api/generate';

  async analizarResiduo(base64: string): Promise<RespuestaIA> {
    try {
      // 1. MOONDREAM: Visión técnica (en inglés)
      const resVisual = await axios.post(this.ollamaUrl, {
        model: 'moondream',
        prompt: `Describe exactly what is inside the container, colors of bags, and materials. No coordinates.`,
        images: [base64],
        stream: false,
        keep_alive: 0,
        options: { temperature: 0, num_predict: 100 }
      }, { timeout: 90000 });

      let hallazgos = resVisual.data.response.trim();
      
      if (hallazgos.includes('[') || hallazgos.length < 5) {
          hallazgos = "Detección visual genérica: Residuos mezclados.";
      }
      
      console.log('--- MOONDREAM DATA: ---', hallazgos);

      await axios.post(this.ollamaUrl, { model: 'moondream', keep_alive: 0 }).catch(() => {}); 

      // 2. QWEN: Traducción y Clasificación (Forzando Español)
      const brainPrompt = `Analiza estos hallazgos visuales: "${hallazgos}".
      
      TU MISIÓN:
      1. Traduce todo al español de forma profesional.
      2. Clasifica el residuo eligiendo SOLO UNO: [organico, plastico, papel, vidrio, metal, peligroso, escombros, químico].
      3. Define peligro: [bajo, medio, alto, critico].

      RESPONDE ÚNICAMENTE CON UN OBJETO JSON DONDE TODOS LOS VALORES ESTÉN EN ESPAÑOL:
      {
        "tipo": "...",
        "peligro": "...",
        "prioridad": 3,
        "colores": "lista de colores en español",
        "reciclable": "SI/NO",
        "manejo": "instrucción técnica en español",
        "titulo": "nombre corto en español",
        "analisis": "explicación detallada en español"
      }
      JSON:`;

      const resBrain = await axios.post(this.ollamaUrl, {
        model: 'qwen2.5-coder:1.5b',
        prompt: brainPrompt,
        stream: false,
        keep_alive: "5m",
        options: { 
          temperature: 0, // Máxima precisión para traducción
          num_predict: 500 
        }
      }, { timeout: 90000 });

      let responseText = resBrain.data.response.trim();
      
      const firstBrace = responseText.indexOf('{');
      const lastBrace = responseText.lastIndexOf('}');
      if (firstBrace === -1) throw new Error('Qwen no generó JSON');

      const jsonString = responseText.substring(firstBrace, lastBrace + 1);
      const parsed = JSON.parse(jsonString);

      // 3. RETORNO UNIFICADO
      return {
        // Limpiamos el tipo por si acaso Qwen mandó la lista completa
        tipo: String(parsed.tipo || 'desconocido').replace(/[\/\[\]]/g, '').split(' ')[0].toLowerCase().trim(),
        peligro: String(parsed.peligro || 'bajo').toLowerCase(),
        prioridad: Number(parsed.prioridad || 1),
        colores: String(parsed.colores || 'no detectado'),
        probabilidadReciclaje: String(parsed.reciclable || 'no'),
        instruccionManejo: String(parsed.manejo || 'Cuidado estándar'),
        titulo: String(parsed.titulo || 'Reporte de Residuo'),
        analisis: String(parsed.analisis || 'Análisis completado'),
        visualRaw: hallazgos 
      };

    } catch (error: any) {
      console.error('--- ERROR EN CADENA IA ---', error?.message);
      return {
        tipo: 'error', peligro: 'bajo', prioridad: 1, colores: 'n/a',
        probabilidadReciclaje: 'n/a', instruccionManejo: 'Revisión manual',
        titulo: 'Error de IA',
        analisis: `Error: ${error?.message}`,
        visualRaw: 'No se pudo obtener descripción visual'
      };
    }
  }
}