-- Shared Ritual material checks for the existing MSMM contracts.
MSMM=MSMM or {}
local M=MSMM
M.SET=0x995
function M.ritual(c)
 return c:IsSetCard(M.SET) and (c:GetOriginalType()&(TYPE_RITUAL|TYPE_MONSTER))==(TYPE_RITUAL|TYPE_MONSTER)
end
function M.level(c)
 return c:IsLocation(LOCATION_SZONE) and c:GetOriginalLevel() or c:GetLevel()
end
function M.boss(c) return c:IsCode(99950070,99950190) end
function M.normalmat(c,rc)
 return c~=rc and c:GetLevel()>0 and c:IsCanBeRitualMaterial(rc)
  and (not c:IsLocation(LOCATION_DECK) or c:IsAbleToGrave())
end
function M.recycled(c,mode)
 return M.ritual(c) and M.level(c)>0 and (not c:IsLocation(LOCATION_SZONE) or c:IsFaceup())
  and (mode=="magia" and M.level(c)==5 and c:IsAbleToRemove() or mode=="timeline" and c:IsAbleToDeck())
end
function M.materials(e,tp,rc,mode)
 if mode=="contract" then
  local g=Duel.GetRitualMaterial(tp)
  g:Merge(Duel.GetMatchingGroup(M.normalmat,tp,LOCATION_DECK,0,nil,rc))
  return g:Filter(M.normalmat,nil,rc)
 elseif mode=="grave" then
  return Duel.GetMatchingGroup(function(c) return c:IsMonster() and c:GetLevel()>0 and c:IsAbleToRemove() end,tp,0,LOCATION_GRAVE,nil)
 else
  return Duel.GetMatchingGroup(M.recycled,tp,LOCATION_GRAVE|LOCATION_SZONE,0,rc,mode)
 end
end
function M.select(e,tp,rc,mode,chk)
 local g=M.materials(e,tp,rc,mode)
 local boss=M.boss(rc)
 if boss and (mode=="contract" or mode=="grave") then return false end
 if mode=="magia" and not boss then return false end
 if boss then g:Match(function(c)return M.level(c)==5 end,nil) end
 if #g==0 then return false end
 local level=rc:GetLevel()
 local min=boss and 5 or 1
 local max=boss and #g or math.min(#g,level)
 local function valid(sg)
  if Duel.GetMZoneCount(tp,sg)<1 then return false end
  if boss then return #sg>=5 end
  local sum=sg:GetSum(M.level)
  if mode=="grave" then return sum<=level end
  return sum>=level
 end
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,min,max,valid,0) end
 return aux.SelectUnselectGroup(g,e,tp,min,max,valid,1,tp,HINTMSG_RITUAL,valid,nil,true)
end
function M.spfilter(c,e,tp,mode)
 return M.ritual(c) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,true,false)
  and M.select(e,tp,c,mode,0)
end
function M.target(e,tp,chk,mode)
 local loc=mode=="grave" and LOCATION_HAND|LOCATION_GRAVE or LOCATION_HAND
 if chk==0 then return Duel.IsExistingMatchingCard(M.spfilter,tp,loc,0,1,nil,e,tp,mode) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
end
function M.summon(e,tp,mode)
 local loc=mode=="grave" and LOCATION_HAND|LOCATION_GRAVE or LOCATION_HAND
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=Duel.SelectMatchingCard(tp,M.spfilter,tp,loc,0,1,1,nil,e,tp,mode):GetFirst()
 if not rc then return end
 local mat=M.select(e,tp,rc,mode,1)
 if not mat or #mat==0 then return end
 local count=#mat
 rc:SetMaterial(mat)
 local reason=REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL
 if mode=="contract" then
  local deck=mat:Filter(Card.IsLocation,nil,LOCATION_DECK)
  local rest=mat-deck
  if #rest>0 then
   Duel.ReleaseRitualMaterial(rest)
   if rest:IsExists(Card.IsLocation,1,nil,LOCATION_HAND|LOCATION_MZONE) then return end
  end
  if #deck>0 and Duel.SendtoGrave(deck,reason)<#deck then return end
 elseif mode=="timeline" then
  if Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,reason)<count then return end
 else
  if Duel.Remove(mat,POS_FACEUP,reason)<count then return end
 end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,true,false,POS_FACEUP)>0 then
  rc:CompleteProcedure()
  if mode=="magia" then
   local ee=Effect.CreateEffect(e:GetHandler())
   ee:SetType(EFFECT_TYPE_SINGLE)
   ee:SetCode(EFFECT_UPDATE_ATTACK)
   ee:SetValue(count*300)
   ee:SetReset(RESET_EVENT|RESETS_STANDARD)
   rc:RegisterEffect(ee)
   local de=ee:Clone();de:SetCode(EFFECT_UPDATE_DEFENSE);rc:RegisterEffect(de)
  end
 end
end
