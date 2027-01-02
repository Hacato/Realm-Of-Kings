--Ultimate D Burst
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(1170)
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_TODECK|CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(Cost.SelfBanish)
 e2:SetTarget(s.fusiontg)
 e2:SetOperation(s.fusionop)
 c:RegisterEffect(e2)
end
s.listed_series={SET_DESTINY_HERO}
s.listed_names={76263644}
function s.filter(c)
 return c:IsFaceup() and (c:IsCode(76263644) or (c:IsSetCard(SET_DESTINY_HERO) and c:IsLevelAbove(8)))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsControler(tp) or tc:IsImmuneToEffect(e) then return end
 local both=tc:IsCode(76263644) and Duel.SelectYesNo(tp,aux.Stringid(id,0))
 local choice=both and 0 or Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
 if both or choice==0 then
  local e1=Effect.CreateEffect(c)
  e1:SetDescription(aux.Stringid(id,1))
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
  e1:SetCode(EFFECT_IMMUNE_EFFECT)
  e1:SetRange(LOCATION_MZONE)
  e1:SetValue(s.efilter)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
  tc:RegisterEffect(e1)
 end
 if both or choice==1 then
  if both then Duel.BreakEffect() end
  -- The lock was applied by this Trap, not as a new monster effect.
  -- A face-down same-incarnation target is still controlled; leaving the
  -- field invalidates the flag, while a control change only suspends it.
  local mark=c:GetFieldID()
  tc:RegisterFlagEffect(id,RESET_EVENT|(RESETS_STANDARD&~RESET_TURN_SET),EFFECT_FLAG_SET_AVAILABLE,1,mark)
  local e2=Effect.CreateEffect(c)
  e2:SetDescription(aux.Stringid(id,2))
  e2:SetType(EFFECT_TYPE_FIELD)
  e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_CLIENT_HINT)
  e2:SetCode(EFFECT_CANNOT_BP)
  e2:SetTargetRange(0,1)
  e2:SetLabelObject(tc)
  e2:SetLabel(mark)
  e2:SetCondition(function(e) return s.bpcon(e,tp) end)
  Duel.RegisterEffect(e2,tp)
  local cleanup=Effect.CreateEffect(c)
  cleanup:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  cleanup:SetCode(EVENT_LEAVE_FIELD)
  cleanup:SetLabelObject(tc)
  cleanup:SetCondition(function(e,tp,eg) return eg:IsContains(e:GetLabelObject()) end)
  cleanup:SetOperation(function(e) e2:Reset() e:Reset() end)
  Duel.RegisterEffect(cleanup,tp)

 end
end
function s.bpcon(e,owner)
 local tc=e:GetLabelObject()
 if not tc:IsLocation(LOCATION_MZONE) or not tc:IsControler(owner) then return false end
 for _,mark in ipairs({tc:GetFlagEffectLabel(id)}) do
  if mark==e:GetLabel() then return true end
 end
 return false
end
function s.efilter(e,te)
 return te:GetOwner()~=e:GetHandler()
end
function s.ffilter(c,e,tp,mg)
 return c:IsType(TYPE_FUSION) and (c:IsCode(76263644) or c:ListsArchetypeAsMaterial(SET_DESTINY_HERO))
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION|MATERIAL_FUSION,tp,false,false)
  and c:CheckFusionMaterial(mg,nil,tp)
end
function s.matfilter(c,e)
 return c:IsMonster() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
  and c:IsAbleToDeck() and not c:IsImmuneToEffect(e) and aux.nvfilter(c)
  and c:IsCanBeFusionMaterial(nil,SUMMON_TYPE_FUSION|MATERIAL_FUSION)
end
function s.materials(e,tp)
 local field_hand=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,nil,e)
 local extra=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,nil,e)
 return field_hand+extra,extra
end
function s.fusiontg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local mg,extra=s.materials(e,tp)
  Fusion.ExtraGroup=extra
  local ok=Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
  Fusion.ExtraGroup=nil
  return ok
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE|LOCATION_REMOVED)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,0,0,LOCATION_MZONE)
end
function s.fusionop(e,tp)
 local mg,extra=s.materials(e,tp)
 Fusion.ExtraGroup=extra
 local g=Duel.GetMatchingGroup(s.ffilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #g==0 then Fusion.ExtraGroup=nil return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
 Fusion.ExtraGroup=nil
 if #mat==0 then return end
 tc:SetMaterial(mat)
 local hidden=mat:Filter(Card.IsFacedown,nil)
 if #hidden>0 then Duel.ConfirmCards(1-tp,hidden) end
 Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 local operated=Duel.GetOperatedGroup()
 if not operated:Includes(mat) or mat:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)~=#mat then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)==0 then return end
 tc:CompleteProcedure()
 local dg=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,tc,tc:GetBaseAttack())
 if #dg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
  Duel.BreakEffect()
  Duel.Destroy(dg,REASON_EFFECT)
 end
end
function s.desfilter(c,atk)
 return c:IsFaceup() and c:GetBaseAttack()<atk and not c:IsSetCard(SET_DESTINY_HERO)
end
