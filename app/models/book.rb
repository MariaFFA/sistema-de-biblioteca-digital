require 'httparty'

class Book < Material
  
  before_validation :fetch_openlibrary_data, on: :create

  validates :isbn, presence: true, uniqueness: true, length: { is: 13 },
                   format: { with: /\A\d+\z/, message: "deve conter apenas números" }
  validates :numero_de_paginas, presence: true, numericality: { only_integer: true, greater_than: 0 }

  validates :doi, absence: true
  validates :duracao_minutos, absence: true

  private

  def fetch_openlibrary_data
    return unless isbn.present? && (title.blank? || numero_de_paginas.blank?)

    Rails.logger.debug "=== fetch_openlibrary_data triggered for ISBN: #{isbn} ==="
    Rails.logger.debug "Initial title: #{title.inspect}, Initial numero_de_paginas: #{numero_de_paginas.inspect}"

    begin
      url = "https://openlibrary.org/api/books?bibkeys=ISBN:#{isbn}&format=json&jscmd=data"
      response = HTTParty.get(url)
      
      unless response.success?
        Rails.logger.error "API da OpenLibrary falhou: Status #{response.code} para ISBN #{isbn}"
        return
      end

      book_data = response.parsed_response["ISBN:#{isbn}"]
      Rails.logger.debug "OpenLibrary Data Received: #{book_data.inspect}"

      if book_data
        if self.title.blank? && book_data['title'].present?
          self.title = book_data['title'] 
          Rails.logger.debug "Setting title to: #{self.title.inspect}"
        end

        if self.numero_de_paginas.blank?
          pages_data = nil
          
          if book_data['number_of_pages'].present?
            pages_data = book_data['number_of_pages']
            Rails.logger.debug "Found 'number_of_pages': #{pages_data.inspect}"
          elsif book_data['pagination'].present?
            pages_data = book_data['pagination'].scan(/\d+/).first 
            Rails.logger.debug "Found 'pagination', extracted digits: #{pages_data.inspect}"
          end
          
          Rails.logger.debug "Extracted pages data: #{pages_data.inspect}"
          
          if pages_data.present?
            self.numero_de_paginas = pages_data.to_i 
            Rails.logger.debug "Setting numero_de_paginas to: #{self.numero_de_paginas.inspect}"
          else
            Rails.logger.debug "Could not find page numbers ('number_of_pages' or 'pagination') in API response."
          end
        end
      else
        Rails.logger.debug "No book_data found for ISBN #{isbn} in API response."
      end
      
    rescue => e
      Rails.logger.error "Erro ao processar dados da OpenLibrary para ISBN #{isbn}: #{e.message}"
      Rails.logger.error e.backtrace.join("\n") 
    end

    Rails.logger.debug "Final title: #{title.inspect}, Final numero_de_paginas: #{numero_de_paginas.inspect}"
    Rails.logger.debug "=== fetch_openlibrary_data finished for ISBN: #{isbn} ==="
  end 

end