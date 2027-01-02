-- Printed Bonding activation-effect copying, shared by the two source cards.
-- The explicit dispatcher covers all actual Normal Bonding Spells/Traps
-- with an activation effect in the restored and current official pools.
ChemicalCopy=ChemicalCopy or {}
local FIRE,WATER,CLUSTER=210385304,85066822,6022371
local routes={
 [45898858]={codes={WATER},loc=LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE},
 [79402185]={codes={WATER,CLUSTER},loc=LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE},
 [6890729]={codes={CLUSTER},loc=LOCATION_HAND|LOCATION_GRAVE},
 [210385306]={codes={FIRE},loc=LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE},
 [210385309]={codes={FIRE},loc=LOCATION_HAND|LOCATION_GRAVE},
 [210385310]={codes={WATER},loc=LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,ep=true},
}
function ChemicalCopy.Route(c)
 if not c or not c:IsSetCard(SET_BONDING) or not (c:IsNormalSpell() or c:IsNormalTrap()) then return nil end
 return routes[c:GetOriginalCode()]
end
function ChemicalCopy.Filter(c,e,tp,route)
 -- These are copies of the named proper Bonding summoning effect, not an
 -- arbitrary "ignore conditions" summon. The stock H2O/D2O/DHO operations
 -- explicitly use true,true and CompleteProcedure, also for the listed GY.
 return c:IsCode(table.unpack(route.codes)) and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
function ChemicalCopy.CanApply(card,e,tp)
 local route=ChemicalCopy.Route(card)
 return route~=nil and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(ChemicalCopy.Filter),tp,route.loc,0,1,nil,e,tp,route)
end
function ChemicalCopy.ScheduleEndDestruction(tc,e,tp)
 local ee=Effect.CreateEffect(e:GetHandler())
 ee:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 ee:SetCode(EVENT_PHASE|PHASE_END)
 ee:SetCountLimit(1)
 ee:SetLabelObject(tc)
 ee:SetLabel(tc:GetFieldID())
 ee:SetCondition(function(ee)
  local sc=ee:GetLabelObject()
  return sc:IsLocation(LOCATION_MZONE) and sc:GetFieldID()==ee:GetLabel()
 end)
 ee:SetOperation(function(ee) Duel.Destroy(ee:GetLabelObject(),REASON_EFFECT) end)
 ee:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(ee,tp)
end
function ChemicalCopy.Apply(card,e,tp)
 local route=ChemicalCopy.Route(card)
 if not route or not ChemicalCopy.CanApply(card,e,tp) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(ChemicalCopy.Filter),tp,route.loc,0,1,1,nil,e,tp,route)
 local tc=g:GetFirst()
 if not tc or Duel.SpecialSummon(tc,0,tp,tp,true,true,POS_FACEUP)==0 then return false end
 tc:CompleteProcedure()
 if route.ep then ChemicalCopy.ScheduleEndDestruction(tc,e,tp) end
 return true
end
