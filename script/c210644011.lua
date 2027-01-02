--Masquerade (Custom)
Duel.LoadScript("fiend-mask-utility.lua")
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
 FiendMask.RegisterCustom(id,s.can,s.resolve)
end
function s.thfilter(c)
 return FiendMask.IsMaskST(c) and not c:IsCode(id) and c:IsAbleToHand()
end
function s.hasmask(c,mode,tp)
 if mode==2 then return c:GetEquipGroup():IsExists(FiendMask.IsMaskEquip,1,nil) end
 return c:GetColumnGroup():IsExists(function(tc) return tc:IsControler(tp) and tc:IsFaceup() and tc:IsLocation(LOCATION_SZONE) and FiendMask.IsMaskST(tc) end,1,nil)
end
function s.clfilter(c,mode,tp)
 return c:IsControlerCanBeChanged() and s.hasmask(c,mode,tp)
end
function s.options(e,tp)
 local modes={}
 if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then modes[#modes+1]=1 end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  for mode=2,3 do
   if Duel.IsExistingMatchingCard(s.clfilter,tp,0,LOCATION_MZONE,1,nil,mode,tp) then modes[#modes+1]=mode end
  end
 end
 return modes
end
function s.can(e,tp) return #s.options(e,tp)>0 end
function s.choose(e,tp)
 local modes=s.options(e,tp)
 if #modes==0 then return nil end
 if #modes==1 then return modes[1] end
 local opts={} for _,mode in ipairs(modes) do opts[#opts+1]=aux.Stringid(id,mode-1) end
 return modes[Duel.SelectOption(tp,table.unpack(opts))+1]
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp) end
 local mode=s.choose(e,tp)
 e:SetLabel(mode)
 if mode==1 then
  e:SetCategory(CATEGORY_TOHAND)
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 else
  e:SetCategory(CATEGORY_CONTROL)
  Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,0,0)
 end
end
function s.operation(e,tp) s.apply(e,tp,e:GetLabel()) end
function s.resolve(e,tp)
 local mode=s.choose(e,tp)
 if not mode then return false end
 return s.apply(e,tp,mode)
end
function s.apply(e,tp,mode)
 if mode==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
  if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
  return false
 end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
 local tc=Duel.SelectMatchingCard(tp,s.clfilter,tp,0,LOCATION_MZONE,1,1,nil,mode,tp):GetFirst()
 if not tc or tc:IsImmuneToEffect(e) then return false end
 -- Use a native conditional control layer, not permanent ownership replacement.
 local ce=Effect.CreateEffect(e:GetHandler())
 ce:SetType(EFFECT_TYPE_SINGLE)
 ce:SetProperty(EFFECT_FLAG_SET_AVAILABLE|EFFECT_FLAG_CANNOT_DISABLE)
 ce:SetCode(EFFECT_SET_CONTROL)
 ce:SetValue(tp)
 ce:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TURN_SET))
 ce:SetCondition(function(ce) return s.hasmask(ce:GetHandler(),mode,tp) end)
 tc:RegisterEffect(ce)
 local cleanup=Effect.CreateEffect(e:GetHandler())
 cleanup:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 cleanup:SetCode(EVENT_ADJUST)
 cleanup:SetLabelObject(tc)
 cleanup:SetCondition(function(e) return not tc:IsLocation(LOCATION_MZONE) or not s.hasmask(tc,mode,tp) end)
 cleanup:SetOperation(function(e) ce:Reset() e:Reset() end)
 Duel.RegisterEffect(cleanup,tp)
 Duel.AdjustInstantly(tc)
 return true
end
