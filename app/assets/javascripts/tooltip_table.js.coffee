table = {}

tableInitialized = false

getTable = ()->
  unless tableInitialized
    if tooltipTable = $('#tooltip-table').data('tooltip-table')
      table = tooltipTable
    tableInitialized = true

  table


getTooltipFor = (tooltipPrefix, id, code)->
  if (tooltipTable = getTable()) && tooltipTable[tooltipPrefix]
    tooltipTable[tooltipPrefix][id]

window['TooltipTable'] = {'getTooltipFor': getTooltipFor}
